package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.entity.XpLog;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.repository.XpLogRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class XpService {

    public static final int GEMS_PER_XP = 5; // 1 gem per 5 XP

    @Autowired
    private XpLogRepository xpLogRepository;

    @Autowired
    private UserRepository userRepository;

    // Award XP + gems and record an activity log entry
    public void award(User user, int amount, String source) {
        if (amount <= 0) return;

        user.setXp(user.getXp() + amount);
        user.setGems(user.getGems() + amount / GEMS_PER_XP);
        userRepository.save(user);

        XpLog log = new XpLog();
        log.setUser(user);
        log.setAmount(amount);
        log.setSource(source);
        log.setLogDate(LocalDate.now());
        log.setCreatedAt(LocalDateTime.now());
        xpLogRepository.save(log);
    }

    public int todayXp(Long userId) {
        return xpLogRepository.findByUserIdAndLogDate(userId, LocalDate.now())
                .stream().mapToInt(XpLog::getAmount).sum();
    }

    public int todayCount(Long userId, String source) {
        return (int) xpLogRepository.findByUserIdAndLogDate(userId, LocalDate.now())
                .stream().filter(l -> source.equals(l.getSource())).count();
    }

    public int weeklyXp(Long userId) {
        LocalDate today = LocalDate.now();
        LocalDate start = weekStart(today);
        return xpLogRepository.findByUserIdAndLogDateBetween(userId, start, today)
                .stream().mapToInt(XpLog::getAmount).sum();
    }

    public long weeklyRank(Long userId) {
        List<Map<String, Object>> board = leaderboard();
        for (int i = 0; i < board.size(); i++) {
            if (board.get(i).get("userId").equals(userId)) {
                return i + 1;
            }
        }
        return 0;
    }

    public List<Map<String, Object>> leaderboard() {
        LocalDate today = LocalDate.now();
        LocalDate start = weekStart(today);
        List<Object[]> rows = xpLogRepository.sumByUserBetween(start, today);

        List<Map<String, Object>> result = new ArrayList<>();
        int rank = 1;
        for (Object[] row : rows) {
            Long userId = (Long) row[0];
            long total = ((Number) row[1]).longValue();
            User u = userRepository.findById(userId).orElse(null);
            if (u == null) continue;

            Map<String, Object> entry = new LinkedHashMap<>();
            entry.put("userId", userId);
            entry.put("rank", rank++);
            entry.put("name", u.getName());
            entry.put("avatar", u.getAvatar());
            entry.put("weeklyXp", total);
            result.add(entry);
        }
        return result;
    }

    // Duolingo-style league tier based on total lifetime XP
    public String tier(int totalXp) {
        if (totalXp >= 8000) return "DIAMOND";
        if (totalXp >= 5000) return "EMERALD";
        if (totalXp >= 3000) return "RUBY";
        if (totalXp >= 1600) return "SAPPHIRE";
        if (totalXp >= 800) return "GOLD";
        if (totalXp >= 300) return "SILVER";
        return "BRONZE";
    }

    private LocalDate weekStart(LocalDate date) {
        return date.minusDays(date.getDayOfWeek().getValue() - 1L); // Monday
    }
}
