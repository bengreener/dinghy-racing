/*
 * Copyright 2022-2024 BG Information Systems Ltd
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License. 
 */

package com.bginfosys.dinghyracing.service;

import java.time.Duration;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.bginfosys.dinghyracing.exceptions.EntryLapsSailedException;
import com.bginfosys.dinghyracing.exceptions.RaceNotFoundException;
import com.bginfosys.dinghyracing.model.DinghyClass;
import com.bginfosys.dinghyracing.model.DirectRace;
import com.bginfosys.dinghyracing.model.Entry;
import com.bginfosys.dinghyracing.model.PursuitRaceDinghyClassStart;
import com.bginfosys.dinghyracing.model.Race;
import com.bginfosys.dinghyracing.model.SignedUp;
import com.bginfosys.dinghyracing.persistence.RaceRepository;
import com.bginfosys.dinghyracing.web.websocket.RaceEventHandler;

@Service
public class RaceService {

	private final RaceRepository raceRepository;
	
	private final RaceEventHandler raceEventHandler;
	
	private final DinghyClassService dinghyClassService;
	
	public RaceService(RaceRepository raceRepository, RaceEventHandler raceEventHandler, DinghyClassService dinghyClassService) {
		this.raceRepository = raceRepository;
		this.raceEventHandler = raceEventHandler;
		this.dinghyClassService = dinghyClassService;
	}
	
	public List<PursuitRaceDinghyClassStart> getPursuitRaceStarts(DirectRace race) {
		List<DinghyClass> sortedDinghyClasses = race.getFleet().getDinghyClasses().stream()
				.sorted((DinghyClass dc1, DinghyClass dc2) -> dc1.getPortsmouthNumber().compareTo(dc2.getPortsmouthNumber()) * -1).collect(Collectors.toList());
		if (sortedDinghyClasses.size() < 1) {
			// A fleet with no specific dinghy classes included is considered an open fleet and any dinghy of any class can sail in it
			sortedDinghyClasses = dinghyClassService.getAllDinghyClasses().stream()
				.sorted((DinghyClass dc1, DinghyClass dc2) -> dc1.getPortsmouthNumber().compareTo(dc2.getPortsmouthNumber()) * -1).collect(Collectors.toList());
		}
		DinghyClass baseClass = sortedDinghyClasses.get(0);
		return sortedDinghyClasses.stream().map(dinghyClass -> {
			// race.duration - (race.duration x dinghyClass.portsmouthNumber / baseClass.portsmouthNumber)
			Duration startOffset = race.getDuration().minus(race.getDuration().multipliedBy(dinghyClass.getPortsmouthNumber().longValue()).dividedBy(baseClass.getPortsmouthNumber().longValue()));
			if (startOffset.getNano() > 0) {
				// raise start offset to next full second; this has the opposite effect of dropping nanos from time sailed for a handicap race
				startOffset = startOffset.minus(Duration.ofNanos(startOffset.getNano())).plus(Duration.ofSeconds(1L));
			}
			return new PursuitRaceDinghyClassStart(dinghyClass, race.getStartTime().plus(startOffset), startOffset);
		}).collect(Collectors.toList());
	}
	
	public Race getRace(Long id) {
		Optional<Race> optRace = raceRepository.findById(id);
		if (optRace.isEmpty()) {
			throw new RaceNotFoundException(id);
		}
		return optRace.get();
	}
	
	@Transactional
	public Race updateCourse(Long raceId, Integer plannedLaps) {
		Optional<Race> optRace = raceRepository.findById(raceId);
		if (optRace.isEmpty()) {
			throw new RaceNotFoundException(raceId);
		}
		DirectRace race = (DirectRace) optRace.get();
		Optional<Entry> optLeadEntry = race.getLeadEntry();
		if (optLeadEntry.isPresent() && optLeadEntry.get().getLapsSailed() > plannedLaps) {
			throw new EntryLapsSailedException("an entry has already sailed " + optLeadEntry.get().getLapsSailed() + " laps");
		}
		race.setPlannedLaps(plannedLaps);
		updateProgressIndicators(race);
		raceEventHandler.updateRace(race);
		return race;
	}
	
	@Transactional
	public Race updateProgressIndicators(DirectRace race) {
		Set<Entry> entriesSet = race.getSignedUp().stream().map(SignedUp::getEntry).filter(e -> e.getScoringAbbreviation() == "").collect(Collectors.toSet()); // hopefully more efficient to create this set and convert to stream as required than to keep filtering entries from Set<SignedUp> 
		if(race.getChequeredFlagFinish()) {
			// get the fastest entry that has finished, if any
			Optional<Entry> optFirstFinisher = entriesSet.stream().filter(e -> e.getEarlyFinish() || (e.getLapsSailed() == race.getPlannedLaps())).sorted((e1, e2) -> e1.getSumOfLapTimes().compareTo(e2.getSumOfLapTimes())).findFirst();
			if (optFirstFinisher.isPresent()) {
				// get all entries that have finished a lap after the winning entry finished
				Set<Entry> finishedEntries = entriesSet.stream().filter(e -> e.getSumOfLapTimes().compareTo(optFirstFinisher.get().getSumOfLapTimes()) >= 0).collect(Collectors.toSet());
				Set<Entry> unfinishedEntries = new HashSet<Entry>(entriesSet);
				unfinishedEntries.removeAll(finishedEntries);
				finishedEntries.forEach(e -> {
					e.setFinishedRace(true);
				});
				unfinishedEntries.forEach(e -> {
					e.setFinishedRace(false);
					e.setOnLastLap(true);
				});
				return race;
			}
		}
		// not a chequered flag finish finish or no winning entry so positions based on number of laps sailed and course length
		entriesSet.forEach(e -> {
			e.setFinishedRace(e.getLapsSailed() == race.getPlannedLaps());
			e.setOnLastLap(e.getLapsSailed() == (race.getPlannedLaps() - 1));
		});
		return race;
	}
}
