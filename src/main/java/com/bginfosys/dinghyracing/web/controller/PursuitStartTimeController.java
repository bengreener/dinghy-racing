package com.bginfosys.dinghyracing.web.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import com.bginfosys.dinghyracing.model.DirectRace;
import com.bginfosys.dinghyracing.service.RaceService;

@Controller
public class PursuitStartTimeController {

	private RaceService raceService;
	
	public PursuitStartTimeController(RaceService raceService) {
		this.raceService = raceService;
	}
	
	@GetMapping("/pursuit-start/{id}")
	public String startTimes(@PathVariable("id") Long id, Model model) {
		DirectRace race = (DirectRace) raceService.getRace(id);
				
		model.addAttribute("race", race);
		model.addAttribute("dinghyClassStarts", raceService.getPursuitRaceStarts(race));
		return "pursuit-start-times";
	}
	
}
