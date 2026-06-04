package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.TaskRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class TaskService {

    @Autowired
    private TaskRepository taskRepository;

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

        return taskRepository.save(task);
    }

    // COMPLETE
    public Task completeTask(Long taskId) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new RuntimeException("Task not found"));
        task.setCompleted(true);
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
