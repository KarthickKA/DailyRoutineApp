package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.TaskRepository;
import com.karthick.dailyroutine.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public class TaskService {

    public static final int XP_PER_TASK = 10;

    @Autowired
    private TaskRepository taskRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private XpService xpService;

    // CREATE
    public Task createTask(Task task) {
        return taskRepository.save(task);
    }

    // READ (single task)
    public Task getTask(Long taskId) {
        return taskRepository.findById(taskId)
                .orElseThrow(() -> new RuntimeException("Task not found"));
    }

    // READ
    public List<Task> getAllTasks(User user) {
        return taskRepository.findByUser(user);
    }

    // UPDATE title + description
    public Task updateTask(Long taskId, Task updatedData) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new RuntimeException("Task not found"));

        if (updatedData.getTitle() != null)
            task.setTitle(updatedData.getTitle());

        if (updatedData.getDescription() != null)
            task.setDescription(updatedData.getDescription());

        if (updatedData.getCategory() != null)
            task.setCategory(updatedData.getCategory());

        if (updatedData.getPriority() != null)
            task.setPriority(updatedData.getPriority());

        return taskRepository.save(task);
    }

    // COMPLETE
    public Task completeTask(Long taskId, String completionNote) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new RuntimeException("Task not found"));

        if (!Boolean.TRUE.equals(task.getCompleted())) {
            task.setCompleted(true);
            task.setCompletedAt(LocalDate.now());

            // the honest line the user wrote about what they actually did
            if (completionNote != null && !completionNote.isBlank()) {
                task.setCompletionNote(completionNote.trim());
            }

            User user = task.getUser();
            if (user != null) {
                xpService.award(user, XP_PER_TASK, "TASK");
            }
        }
        return taskRepository.save(task);
    }

    // DELETE
    public void deleteTask(Long taskId) {
        taskRepository.deleteById(taskId);
    }

    // STATS for profile
    public Map<String, Long> getTaskStats(User user) {
        List<Task> all = taskRepository.findByUser(user);
        long total     = all.size();
        long completed = all.stream().filter(Task::getCompleted).count();
        long pending   = total - completed;
        return Map.of(
                "total",     total,
                "completed", completed,
                "pending",   pending
        );
    }
}
