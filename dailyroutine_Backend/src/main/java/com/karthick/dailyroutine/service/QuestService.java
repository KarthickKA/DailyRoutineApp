package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.DailyQuest;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.DailyQuestRepository;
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
public class QuestService {

    @Autowired
    private DailyQuestRepository questRepository;

    @Autowired
    private XpService xpService;

    public List<Map<String, Object>> getTodayQuests(User user) {
        LocalDate today = LocalDate.now();
        ensureQuests(user, today);

        List<Map<String, Object>> result = new ArrayList<>();
        for (DailyQuest q : questRepository.findByUserIdAndQuestDate(user.getId(), today)) {
            int progress = progress(user.getId(), q.getType());

            Map<String, Object> dto = new LinkedHashMap<>();
            dto.put("id", q.getId());
            dto.put("type", q.getType());
            dto.put("title", q.getTitle());
            dto.put("description", q.getDescription());
            dto.put("target", q.getTarget());
            dto.put("progress", Math.min(progress, q.getTarget()));
            dto.put("rewardXp", q.getRewardXp());
            dto.put("rewardGems", q.getRewardGems());
            dto.put("claimed", q.isClaimed());
            result.add(dto);
        }
        return result;
    }

    public Map<String, Object> claim(User user, Long questId) {
        DailyQuest quest = questRepository.findById(questId)
                .orElseThrow(() -> new RuntimeException("Quest not found"));

        if (!quest.getUser().getId().equals(user.getId())) {
            throw new RuntimeException("Unauthorized");
        }
        if (quest.isClaimed()) {
            return Map.of(
                    "message", "Quest already claimed",
                    "claimed", true,
                    "xp", user.getXp(),
                    "gems", user.getGems()
            );
        }
        if (progress(user.getId(), quest.getType()) < quest.getTarget()) {
            throw new RuntimeException("Quest not complete yet");
        }

        quest.setClaimed(true);
        questRepository.save(quest);

        xpService.award(user, quest.getRewardXp(), "QUEST");

        return Map.of(
                "message", "Quest claimed!",
                "claimed", true,
                "xp", user.getXp(),
                "gems", user.getGems(),
                "rewardXp", quest.getRewardXp(),
                "rewardGems", quest.getRewardGems()
        );
    }

    private void ensureQuests(User user, LocalDate today) {
        ensure(user, today, "TASKS", "Complete 3 tasks",
                "Finish any 3 tasks today", 3, 20);
        ensure(user, today, "HABITS", "Check in 2 habits",
                "Log 2 habit check-ins", 2, 15);
        ensure(user, today, "XP", "Earn 30 XP",
                "Gain 30 XP from any activity", 30, 20);
        ensure(user, today, "CHALLENGE", "Win the daily challenge",
                "Complete today's challenge", 1, 25);
    }

    private void ensure(User user, LocalDate today, String type,
                        String title, String description, int target, int rewardXp) {
        boolean exists = questRepository
                .findByUserIdAndTypeAndQuestDate(user.getId(), type, today)
                .isPresent();
        if (exists) return;

        DailyQuest quest = new DailyQuest();
        quest.setUser(user);
        quest.setType(type);
        quest.setTitle(title);
        quest.setDescription(description);
        quest.setTarget(target);
        quest.setRewardXp(rewardXp);
        quest.setRewardGems(rewardXp / XpService.GEMS_PER_XP);
        quest.setQuestDate(today);
        quest.setClaimed(false);
        questRepository.save(quest);
    }

    private int progress(Long userId, String type) {
        switch (type) {
            case "TASKS":
                return xpService.todayCount(userId, "TASK");
            case "HABITS":
                return xpService.todayCount(userId, "HABIT");
            case "CHALLENGE":
                return xpService.todayCount(userId, "CHALLENGE");
            case "XP":
                return xpService.todayXp(userId);
        }
        return 0;
    }
}
