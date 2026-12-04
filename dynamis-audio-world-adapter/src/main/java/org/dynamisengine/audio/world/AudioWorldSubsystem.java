package org.dynamisengine.audio.world;

import java.util.Optional;
import java.util.Set;
import org.dynamisengine.audio.core.AcousticEventQueueImpl;
import org.dynamisengine.audio.core.AcousticSnapshotManager;
import org.dynamisengine.audio.designer.MixSnapshotManager;
import org.dynamisengine.audio.dsp.SoftwareMixer;
import org.dynamisengine.audio.dsp.device.AudioDeviceManager;
import org.dynamisengine.audio.dsp.device.NullAudioDevice;
import org.dynamisengine.core.lifecycle.DynamisInitException;
import org.dynamisengine.core.lifecycle.DynamisShutdownException;
import org.dynamisengine.core.lifecycle.DynamisSubsystem;
import org.dynamisengine.core.lifecycle.DynamisTickException;
import org.dynamisengine.core.lifecycle.InitContext;
import org.dynamisengine.core.lifecycle.SubsystemHealth;
import org.dynamisengine.core.lifecycle.TickContext;
import org.dynamisengine.core.lifecycle.WorldTelemetrySnapshot;

/**
 * Bridges DynamisAudio's real runtime into the WorldEngine subsystem contract.
 *
 * <p>Creates a SoftwareMixer and AudioDeviceManager, discovers the platform
 * backend (CoreAudio on macOS, ALSA on Linux, WASAPI on Windows), and
 * provides real AudioTelemetry via {@link #captureTelemetry()}.
 *
 * <p>Audio runs on its own threads — no per-tick work is needed.
 */
public final class AudioWorldSubsystem implements DynamisSubsystem {

    private SoftwareMixer mixer;
    private AudioDeviceManager deviceManager;
    private volatile boolean initialized = false;
    private volatile String lastError = null;

    @Override public String subsystemName() { return WorldTelemetrySnapshot.AUDIO; }
    @Override public Set<String> dependencies() { return Set.of(); }

    @Override
    public void initialize(InitContext context) throws DynamisInitException {
        try {
            AcousticSnapshotManager snapshotMgr = new AcousticSnapshotManager();
            AcousticEventQueueImpl eventQueue = new AcousticEventQueueImpl();
            MixSnapshotManager mixSnapshotMgr = new MixSnapshotManager();

            this.mixer = new SoftwareMixer(snapshotMgr, eventQueue,
                    new NullAudioDevice(), mixSnapshotMgr);

            this.deviceManager = new AudioDeviceManager();
            deviceManager.initialize(mixer);

            initialized = true;
        } catch (Exception e) {
            lastError = e.getMessage();
            initialized = true; // Non-fatal — engine can run without audio
        }
    }

    @Override
    public void start() throws DynamisInitException {
        if (initialized && deviceManager != null) {
            try {
                deviceManager.start();
            } catch (Exception e) {
                lastError = "Audio start failed: " + e.getMessage();
            }
        }
    }

    @Override
    public void tick(TickContext context) throws DynamisTickException {
        // Audio runs on its own threads — no per-tick work here
    }

    @Override
    public void stop() throws DynamisShutdownException {
        if (deviceManager != null) {
            deviceManager.stop();
        }
    }

    @Override
    public void shutdown() throws DynamisShutdownException {
        if (deviceManager != null) {
            deviceManager.shutdown();
        }
        initialized = false;
    }

    @Override
    public SubsystemHealth health() {
        if (!initialized) return SubsystemHealth.absent(subsystemName());
        if (lastError != null) return SubsystemHealth.degraded(subsystemName(), lastError, 0);
        if (deviceManager != null && deviceManager.isRunning()) {
            return SubsystemHealth.healthy(subsystemName(), 0);
        }
        return SubsystemHealth.degraded(subsystemName(), "device manager not running", 0);
    }

    @Override
    public Optional<Object> captureTelemetry() {
        if (deviceManager != null) {
            return Optional.of(deviceManager.captureTelemetry());
        }
        return Optional.empty();
    }

    public AudioDeviceManager deviceManager() { return deviceManager; }
    public SoftwareMixer mixer() { return mixer; }
}
