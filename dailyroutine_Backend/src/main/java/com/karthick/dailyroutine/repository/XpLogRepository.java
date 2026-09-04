package com.karthick.dailyroutine.repository;

import com.karthick.dailyroutine.entity.XpLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;

public interface XpLogRepository extends JpaRepository<XpLog, Long> {

    List<XpLog> findByUserIdAndLogDate(Long userId, LocalDate logDate);

    List<XpLog> findByUserIdAndLogDateBetween(Long userId, LocalDate start, LocalDate end);

    @Query("SELECT l.user.id, SUM(l.amount) FROM XpLog l " +
            "WHERE l.logDate BETWEEN :start AND :end " +
            "GROUP BY l.user.id ORDER BY SUM(l.amount) DESC")
    List<Object[]> sumByUserBetween(@Param("start") LocalDate start, @Param("end") LocalDate end);
}
