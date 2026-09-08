package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface JournalEntryRepository extends JpaRepository<JournalEntry, UUID> {
    Optional<JournalEntry> findByUserAndEntryDate(User user, LocalDate entryDate);

    List<JournalEntry> findTop20ByUserOrderByEntryDateDesc(User user);
}

