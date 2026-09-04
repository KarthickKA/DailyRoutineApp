package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.QuestService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/quests")
public class QuestController {

    @Autowired
    private QuestService questService;

    @Autowired
    private UserRepository userRepository;

    private User getUser(Principal principal) {
        return userRepository.findByEmail(principal.getName()).orElseThrow();
    }

    @GetMapping("/today")
    public List<Map<String, Object>> todayQuests(Principal principal) {
        return questService.getTodayQuests(getUser(principal));
    }

    @PostMapping("/{id}/claim")
    public Map<String, Object> claim(@PathVariable Long id, Principal principal) {
        return questService.claim(getUser(principal), id);
    }
}
