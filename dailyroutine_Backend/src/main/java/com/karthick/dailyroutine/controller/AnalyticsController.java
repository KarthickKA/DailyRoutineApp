package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.Habit;
import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.HabitRepository;
import com.karthick.dailyroutine.repository.TaskRepository;
import com.karthick.dailyroutine.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/analytics")
public class AnalyticsController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private TaskRepository taskRepository;

    @Autowired
    private HabitRepository habitRepository;

    @GetMapping("/weekly")
    @Transactional(readOnly = true)
    public Map<String, Object> weekly(Principal principal) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();

        List<Task> tasks = taskRepository.findByUser(user);
        List<Habit> habits = habitRepository.findByUser(user);
        LocalDate today = LocalDate.now();

        List<Map<String, Object>> days = new ArrayList<>();
        long totalTasksDone = 0;
        long totalCheckIns = 0;

        for (int i = 6; i >= 0; i--) {
            LocalDate day = today.minusDays(i);
            long tasksDone = tasks.stream()
                    .filter(t -> day.equals(t.getCompletedAt()))
                    .count();
            long checkIns = habits.stream()
                    .filter(h -> h.getCheckIns().contains(day))
                    .count();

            Map<String, Object> entry = new HashMap<>();
            entry.put("date", day.toString());
            entry.put("tasks", tasksDone);
            entry.put("habits", checkIns);
            days.add(entry);

            totalTasksDone += tasksDone;
            totalCheckIns += checkIns;
        }

        Map<String, Object> response = new HashMap<>();
        response.put("days", days);
        response.put("totalTasksDone", totalTasksDone);
        response.put("totalCheckIns", totalCheckIns);
        return response;
    }
}
