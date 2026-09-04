package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.Habit;
import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.HabitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class BadgeService {

    @Autowired
    private TaskService taskService;

    @Autowired
    private StreakService streakService;

    @Autowired
    private HabitRepository habitRepository;

    @Transactional(readOnly = true)
    public List<Map<String, Object>> getBadges(User user) {
        long completedTasks = taskService.getTaskStats(user).get("completed");
        Streak streak = streakService.getStreak(user.getId());
        int currentStreak = streak != null ? streak.getCurrentStreak() : 0;
        int xp = user.getXp();
        int level = user.getLevel();
        long habitCount = habitRepository.countByUser(user);
        long habitCheckIns = habitRepository.findByUser(user).stream()
                .mapToInt(h -> h.getCheckIns().size())
                .sum();

        List<Map<String, Object>> badges = new ArrayList<>();
        add(badges, "🌱", "First Task", "Complete your first task", completedTasks >= 1);
        add(badges, "⚡", "Task Rookie", "Complete 10 tasks", completedTasks >= 10);
        add(badges, "🏆", "Task Master", "Complete 50 tasks", completedTasks >= 50);
        add(badges, "🔥", "On Fire", "Reach a 3-day streak", currentStreak >= 3);
        add(badges, "🎯", "Unstoppable", "Reach a 7-day streak", currentStreak >= 7);
        add(badges, "👑", "Legendary", "Reach a 30-day streak", currentStreak >= 30);
        add(badges, "🚀", "Rising Star", "Reach level 5", level >= 5);
        add(badges, "🌟", "Superstar", "Reach level 10", level >= 10);
        add(badges, "💪", "Habit Builder", "Create your first habit", habitCount >= 1);
        add(badges, "📅", "Consistent", "10 habit check-ins", habitCheckIns >= 10);
        return badges;
    }

    private void add(List<Map<String, Object>> list, String icon, String name,
                     String description, boolean unlocked) {
        Map<String, Object> badge = new LinkedHashMap<>();
        badge.put("icon", icon);
        badge.put("name", name);
        badge.put("description", description);
        badge.put("unlocked", unlocked);
        list.add(badge);
    }
}
