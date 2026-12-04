package org.dynamisengine.audio.world;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.dynamisengine.core.lifecycle.DynamisSubsystem;
import org.dynamisengine.core.lifecycle.SubsystemHealth;
import org.dynamisengine.core.lifecycle.TickContext;
import org.junit.jupiter.api.Test;

class AudioWorldSubsystemTest {
    @Test
    void reportsHealthThroughCore() {
        DynamisSubsystem subsystem = new AudioWorldSubsystem();
        subsystem.tick(TickContext.of(4, 0.016, 0.064));
        assertEquals("Audio", subsystem.subsystemName());
        assertEquals(SubsystemHealth.absent("Audio"), subsystem.health());
        subsystem.shutdown();
    }
}
