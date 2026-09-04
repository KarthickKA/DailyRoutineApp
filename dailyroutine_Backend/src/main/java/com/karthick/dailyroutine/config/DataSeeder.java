package com.karthick.dailyroutine.config;

import com.karthick.dailyroutine.entity.DailyChallenge;
import com.karthick.dailyroutine.repository.DailyChallengeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class DataSeeder implements CommandLineRunner {

    @Autowired
    private DailyChallengeRepository challengeRepository;

    @Override
    public void run(String... args) {
        if (challengeRepository.count() > 0) return;

        challengeRepository.save(new DailyChallenge("Drink 8 glasses of water", "Stay hydrated throughout the day. Your brain and body will thank you!", "Easy", 10));
        challengeRepository.save(new DailyChallenge("Walk 10,000 steps", "Get moving and hit that golden step goal.", "Medium", 20));
        challengeRepository.save(new DailyChallenge("Read for 20 minutes", "Feed your mind with a few pages of a good book.", "Easy", 10));
        challengeRepository.save(new DailyChallenge("Meditate for 10 minutes", "Take a breath, clear your mind, reset your focus.", "Easy", 10));
        challengeRepository.save(new DailyChallenge("No social media for 2 hours", "Give your attention a break and reclaim your time.", "Hard", 30));
        challengeRepository.save(new DailyChallenge("Write down 3 things you're grateful for", "Gratitude is the fastest path to happiness.", "Easy", 10));
        challengeRepository.save(new DailyChallenge("Exercise for 30 minutes", "Sweat a little and boost your mood.", "Medium", 20));
        challengeRepository.save(new DailyChallenge("Tidy up your workspace", "A clean space makes for a clear mind.", "Easy", 10));
        challengeRepository.save(new DailyChallenge("Learn something new for 15 minutes", "Watch a video, read an article, level up your skills.", "Medium", 20));
        challengeRepository.save(new DailyChallenge("Call or text a friend", "Connect with someone you care about today.", "Easy", 10));
        challengeRepository.save(new DailyChallenge("Sleep before midnight", "Prioritize rest — future you will be unstoppable.", "Hard", 30));
        challengeRepository.save(new DailyChallenge("Stretch for 10 minutes", "Loosen up those muscles and improve your posture.", "Easy", 10));

        System.out.println("✅ Seeded " + challengeRepository.count() + " daily challenges");
    }
}
