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

package com.bginfosys.dinghyracing.web.controller;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import com.bginfosys.dinghyracing.model.Race;
import com.bginfosys.dinghyracing.model.SignedUp;
import com.bginfosys.dinghyracing.service.RaceService;

@Controller
public class RaceResultController {

	private RaceService raceService;
	
	public RaceResultController(RaceService raceService) {
		this.raceService = raceService;
	}
	
	@GetMapping("/race-result/{id}")
	public String raceResult(@PathVariable("id") Long id, Model model) {
		Race race = raceService.getRace(id);
		List<SignedUp> signedUp = new ArrayList<SignedUp>(race.getSignedUp());
		signedUp.sort(Comparator.comparing(SignedUp::getPosition));
		model.addAttribute("race", race);
		model.addAttribute("signedUp", signedUp);
		return "race-result";
	}
}
