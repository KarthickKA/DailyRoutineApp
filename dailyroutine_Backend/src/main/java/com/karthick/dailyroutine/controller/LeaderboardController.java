package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.XpService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/leaderboard")
public class LeaderboardController {

    @Autowired
    private XpService xpService;

    @Autowired
    private UserRepository userRepository;

    @GetMapping
    public Map<String, Object> leaderboard(Principal principal) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();

        List<Map<String, Object>> entries = xpService.leaderboard();
        long rank = xpService.weeklyRank(user.getId());

        Map<String, Object> me = new LinkedHashMap<>();
        me.put("name", user.getName());
        me.put("avatar", user.getAvatar());
        me.put("weeklyXp", xpService.weeklyXp(user.getId()));
        me.put("rank", rank);
        me.put("tier", xpService.tier(user.getXp()));
        me.put("totalXp", user.getXp());
        me.put("gems", user.getGems());

        Map<String, Object> response = new LinkedHashMap<>();
        response.put("me", me);
        response.put("entries", entries);
        return response;
    }
}
