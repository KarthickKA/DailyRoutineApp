package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.Habit;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.HabitRepository;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.HabitService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/habits")
public class HabitController {

    @Autowired
    private HabitService habitService;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private HabitRepository habitRepository;

    private User getUser(Principal principal) {
        return userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    private void checkOwnership(Habit habit, User user) {
        if (habit == null || habit.getUser() == null
                || !habit.getUser().getId().equals(user.getId())) {
            throw new SecurityException("Access denied");
        }
    }

    @GetMapping
    public List<Map<String, Object>> getHabits(Principal principal) {
        return habitService.getHabits(getUser(principal));
    }

    @PostMapping
    public Habit createHabit(@Valid @RequestBody HabitDto body, Principal principal) {
        User user = getUser(principal);
        Habit habit = new Habit();
        habit.setName(body.name());
        habit.setIcon(body.icon());
        return habitService.createHabit(habit, user);
    }

    @PutMapping("/{id}")
    public Habit updateHabit(@PathVariable Long id,
                             @Valid @RequestBody HabitDto body,
                             Principal principal) {
        User user = getUser(principal);
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        checkOwnership(habit, user);
        return habitService.updateHabit(id, body.name(), body.icon());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteHabit(
            @PathVariable Long id, Principal principal) {
        User user = getUser(principal);
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        checkOwnership(habit, user);
        habitService.deleteHabit(id);
        return ResponseEntity.ok(Map.of("message", "Habit deleted"));
    }

    @PutMapping("/{id}/checkin")
    public Map<String, Object> checkIn(@PathVariable Long id, Principal principal) {
        User user = getUser(principal);
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        checkOwnership(habit, user);
        return habitService.toggleCheckIn(id);
    }

    public record HabitDto(
            @NotBlank @Size(max = 100) String name,
            @Size(max = 10) String icon
    ) {}
}
