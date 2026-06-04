package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.TaskService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/tasks")
public class TaskController {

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
    public Task completeTask(@PathVariable Long id, Principal principal) {
        Task task = taskService.getTask(id);
        User currentUser = getUser(principal);
        if (!task.getUser().getId().equals(currentUser.getId())) {
            throw new RuntimeException("Unauthorized");
        }
        return taskService.completeTask(id);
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
