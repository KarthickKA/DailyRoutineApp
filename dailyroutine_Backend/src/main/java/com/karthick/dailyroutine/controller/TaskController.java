package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.TaskService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/tasks")
public class TaskController {

    // Kind anti-cheat: a task must exist for a few seconds before it can be done
    private static final Duration MIN_REAL_WORK = Duration.ofSeconds(30);

    @Autowired
    private TaskService taskService;

    @Autowired
    private UserRepository userRepository;

    private User getUser(Principal principal) {
        return userRepository.findByEmail(principal.getName()).orElseThrow();
    }

    // CREATE
    @PostMapping
    public Task createTask(@RequestBody Task task, Principal principal) {
        task.setUser(getUser(principal));
        task.setCreatedAt(LocalDateTime.now());
        return taskService.createTask(task);
    }

    // READ
    @GetMapping
    public List<Task> getTasks(Principal principal) {
        return taskService.getAllTasks(getUser(principal));
    }

    // UPDATE
    @PutMapping("/{id}")
    public Task updateTask(
            @PathVariable Long id,
            @RequestBody Task updatedData,
            Principal principal
    ) {
        Task task = taskService.getTask(id);
        User currentUser = getUser(principal);
        if (!task.getUser().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Unauthorized");
        }
        return taskService.updateTask(id, updatedData);
    }

    // COMPLETE
    @PutMapping("/{id}/complete")
    public ResponseEntity<?> completeTask(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body,
            Principal principal) {
        Task task = taskService.getTask(id);
        User currentUser = getUser(principal);
        if (!task.getUser().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Unauthorized");
        }

        // Kind anti-cheat: stop the "insta-checkmark" without being mean
        if (!Boolean.TRUE.equals(task.getCompleted()) && task.getCreatedAt() != null) {
            Duration age = Duration.between(task.getCreatedAt(), LocalDateTime.now());
            if (age.compareTo(MIN_REAL_WORK) < 0) {
                return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of(
                        "success", false,
                        "message", "Hold on — you just created this! 🎯 " +
                                "Take a real moment to actually do it, then mark it done."
                ));
            }
        }

        // the user's own honest note about what they actually did
        String completionNote = null;
        if (body != null && body.get("completionNote") != null
                && !body.get("completionNote").isBlank()) {
            completionNote = body.get("completionNote").trim();
        }

        return ResponseEntity.ok(taskService.completeTask(id, completionNote));
    }

    // DELETE
    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteTask(@PathVariable Long id, Principal principal) {
        Task task = taskService.getTask(id);
        User currentUser = getUser(principal);
        if (!task.getUser().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Unauthorized");
        }
        taskService.deleteTask(id);
        return ResponseEntity.ok(Map.of("message", "Task deleted"));
    }

    // STATS
    @GetMapping("/stats")
    public Map<String, Long> getStats(Principal principal) {
        return taskService.getTaskStats(getUser(principal));
    }
}
