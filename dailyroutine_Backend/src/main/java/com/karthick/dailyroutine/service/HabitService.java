package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.Habit;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.HabitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@Transactional
public class HabitService {

    public static final int XP_PER_CHECK_IN = 5;

    @Autowired
    private HabitRepository habitRepository;

    @Autowired
    private XpService xpService;

    public Habit createHabit(Habit habit, User user) {
        habit.setUser(user);
        return habitRepository.save(habit);
    }

    public List<Map<String, Object>> getHabits(User user) {
        List<Habit> habits = habitRepository.findByUser(user);
        List<Map<String, Object>> result = new ArrayList<>();
        LocalDate today = LocalDate.now();

        for (Habit h : habits) {
            result.add(toDto(h, today));
        }
        return result;
    }

    public Habit updateHabit(Long id, String name, String icon) {
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        if (name != null && !name.isBlank()) habit.setName(name);
        if (icon != null && !icon.isBlank()) habit.setIcon(icon);
        return habitRepository.save(habit);
    }

    public void deleteHabit(Long id) {
        habitRepository.deleteById(id);
    }

    public Map<String, Object> toggleCheckIn(Long id) {
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));

        LocalDate today = LocalDate.now();
        boolean nowChecked;

        if (habit.getCheckIns().contains(today)) {
            habit.getCheckIns().remove(today);
            nowChecked = false;
        } else {
            habit.getCheckIns().add(today);
            nowChecked = true;

            User user = habit.getUser();
            if (user != null) {
                xpService.award(user, XP_PER_CHECK_IN, "HABIT");
            }
        }

        habitRepository.save(habit);

        Map<String, Object> dto = toDto(habit, today);
        dto.put("checkedIn", nowChecked);
        return dto;
    }

    public long getTotalCheckIns(User user) {
        return habitRepository.findByUser(user).stream()
                .mapToInt(h -> h.getCheckIns().size())
                .sum();
    }

    private Map<String, Object> toDto(Habit habit, LocalDate today) {
        Map<String, Object> dto = new LinkedHashMap<>();
        dto.put("id", habit.getId());
        dto.put("name", habit.getName());
        dto.put("icon", habit.getIcon());
        dto.put("completedToday", habit.getCheckIns().contains(today));
        dto.put("totalCheckIns", habit.getCheckIns().size());

        List<Boolean> week = new ArrayList<>();
        for (int i = 6; i >= 0; i--) {
            week.add(habit.getCheckIns().contains(today.minusDays(i)));
        }
        dto.put("week", week);
        return dto;
    }
}
