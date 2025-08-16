#include "../include/juce_audio_engine.h"

// Include JUCE headers
#include <juce_audio_basics/juce_audio_basics.h>
#include <juce_audio_devices/juce_audio_devices.h>
#include <juce_audio_formats/juce_audio_formats.h>
#include <juce_audio_processors/juce_audio_processors.h>
#include <juce_audio_utils/juce_audio_utils.h>
#include <juce_core/juce_core.h>
#include <juce_dsp/juce_dsp.h>

#include <thread>
#include <mutex>
#include <atomic>
#include <chrono>

using namespace juce;

// Internal implementation class using PIMPL pattern
class JuceAudioEngine::Impl : public AudioIODeviceCallback,
                               public MidiInputCallback {
public:
    Impl() : 
        audioDeviceManager_(std::make_unique<AudioDeviceManager>()),
        formatManager_(std::make_unique<AudioFormatManager>()),
        reverb_(std::make_unique<Reverb>()),
        spectralAnalyzer_(2048) {
        
        // Register basic audio formats
        formatManager_->registerBasicFormats();
        
        // Setup default reverb parameters
        Reverb::Parameters reverbParams;
        reverbParams.roomSize = 0.5f;
        reverbParams.damping = 0.5f;
        reverbParams.wetLevel = 0.3f;
        reverbParams.dryLevel = 0.4f;
        reverb_->setParameters(reverbParams);
    }
    
    ~Impl() {
        shutdown();
    }
    
    bool initialize() {
        if (initialized_) return true;
        
        try {
            // Initialize audio device manager
            auto result = audioDeviceManager_->initialiseWithDefaultDevices(2, 2);
            if (result.isNotEmpty()) {
                juce::Logger::writeToLog("Failed to initialize audio device: " + result);
                return false;
            }
            
            // Set this as the audio callback
            audioDeviceManager_->addAudioCallback(this);
            
            // Initialize MIDI
            initializeMIDI();
            
            initialized_ = true;
            return true;
        } catch (const std::exception& e) {
            juce::Logger::writeToLog("Exception during initialization: " + juce::String(e.what()));
            return false;
        }
    }
    
    void shutdown() {
        if (!initialized_) return;
        
        stopProcessing();
        
        audioDeviceManager_->removeAudioCallback(this);
        audioDeviceManager_->closeAudioDevice();
        
        // Close MIDI devices
        for (auto& input : midiInputs_) {
            input.second->stop();
        }
        midiInputs_.clear();
        midiOutputs_.clear();
        
        initialized_ = false;
    }
    
    void startProcessing() {
        processing_ = true;
        
        // Start level monitoring thread
        if (!levelMonitorThread_.joinable()) {
            levelMonitorThread_ = std::thread([this]() {
                levelMonitorLoop();
            });
        }
    }
    
    void stopProcessing() {
        processing_ = false;
        
        if (levelMonitorThread_.joinable()) {
            levelMonitorThread_.join();
        }
    }
    
    std::vector<std::string> getAudioDevices() {
        std::vector<std::string> devices;
        
        auto* deviceType = audioDeviceManager_->getCurrentDeviceTypeObject();
        if (deviceType != nullptr) {
            auto deviceNames = deviceType->getDeviceNames();
            for (const auto& name : deviceNames) {
                devices.push_back(name.toStdString());
            }
        }
        
        return devices;
    }
    
    bool setAudioDevice(const std::string& deviceName) {
        auto* deviceType = audioDeviceManager_->getCurrentDeviceTypeObject();
        if (deviceType == nullptr) return false;
        
        AudioDeviceManager::AudioDeviceSetup setup;
        audioDeviceManager_->getAudioDeviceSetup(setup);
        
        setup.outputDeviceName = juce::String(deviceName);
        setup.inputDeviceName = juce::String(deviceName);
        
        auto result = audioDeviceManager_->setAudioDeviceSetup(setup, true);
        return result.isEmpty();
    }
    
    void setSampleRate(double sampleRate) {
        AudioDeviceManager::AudioDeviceSetup setup;
        audioDeviceManager_->getAudioDeviceSetup(setup);
        setup.sampleRate = sampleRate;
        audioDeviceManager_->setAudioDeviceSetup(setup, true);
    }
    
    void setBufferSize(int bufferSize) {
        AudioDeviceManager::AudioDeviceSetup setup;
        audioDeviceManager_->getAudioDeviceSetup(setup);
        setup.bufferSize = bufferSize;
        audioDeviceManager_->setAudioDeviceSetup(setup, true);
    }
    
    // AudioIODeviceCallback implementation
    void audioDeviceIOCallbackWithContext(const float* const* inputChannelData,
                                        int numInputChannels,
                                        float* const* outputChannelData,
                                        int numOutputChannels,
                                        int numSamples,
                                        const AudioIODeviceCallbackContext& context) override {
        
        if (!processing_) {
            // Clear output if not processing
            for (int channel = 0; channel < numOutputChannels; ++channel) {
                if (outputChannelData[channel] != nullptr) {
                    FloatVectorOperations::clear(outputChannelData[channel], numSamples);
                }
            }
            return;
        }
        
        // Create audio buffer for processing
        AudioBuffer<float> buffer(outputChannelData, numOutputChannels, numSamples);
        buffer.clear();
        
        // Process synthesis
        processSynthesis(buffer);
        
        // Apply effects
        applyEffects(buffer);
        
        // Calculate levels for monitoring
        updateAudioLevels(inputChannelData, outputChannelData, numInputChannels, numOutputChannels, numSamples);
        
        // Update spectral analysis
        updateSpectralAnalysis(buffer);
    }
    
    void audioDeviceAboutToStart(AudioIODevice* device) override {
        currentSampleRate_ = device->getCurrentSampleRate();
        currentBufferSize_ = device->getCurrentBufferSizeSamples();
        
        // Initialize FFT analyzer (FFT class doesn't have prepare method)
        // The FFT is initialized with the order in the constructor
    }
    
    void audioDeviceStopped() override {
        // Clean up when audio device stops
    }
    
    // MIDI callback implementation
    void handleIncomingMidiMessage(MidiInput* source, const MidiMessage& message) override {
        // Handle incoming MIDI messages
        if (message.isNoteOn()) {
            playNote(message.getNoteNumber(), message.getVelocity() / 127.0);
        } else if (message.isNoteOff()) {
            stopNote(message.getNoteNumber());
        }
    }
    
    void playNote(int midiNote, double velocity) {
        std::lock_guard<std::mutex> lock(synthMutex_);
        
        // Simple sine wave synthesis for demonstration
        SynthVoice voice;
        voice.midiNote = midiNote;
        voice.frequency = MidiMessage::getMidiNoteInHertz(midiNote);
        voice.velocity = velocity;
        voice.phase = 0.0;
        voice.isPlaying = true;
        voice.envelope = 0.0;
        
        activeVoices_[midiNote] = voice;
    }
    
    void stopNote(int midiNote) {
        std::lock_guard<std::mutex> lock(synthMutex_);
        
        auto it = activeVoices_.find(midiNote);
        if (it != activeVoices_.end()) {
            it->second.isPlaying = false;
        }
    }
    
    void setOscillatorType(const std::string& type) {
        std::lock_guard<std::mutex> lock(synthMutex_);
        currentOscillatorType_ = type;
    }
    
    std::vector<double> getSpectralData() {
        std::lock_guard<std::mutex> lock(spectralMutex_);
        return lastSpectralData_;
    }
    
    double getInputLevel() {
        return inputLevel_.load();
    }
    
    double getOutputLevel() {
        return outputLevel_.load();
    }

private:
    struct SynthVoice {
        int midiNote = 0;
        double frequency = 440.0;
        double velocity = 0.0;
        double phase = 0.0;
        double envelope = 0.0;
        bool isPlaying = false;
    };
    
    void initializeMIDI() {
        // Scan for MIDI devices
        auto midiInputs = MidiInput::getAvailableDevices();
        auto midiOutputs = MidiOutput::getAvailableDevices();
        
        // Log available devices
        for (const auto& device : midiInputs) {
            juce::Logger::writeToLog("Found MIDI input: " + device.name);
        }
        
        for (const auto& device : midiOutputs) {
            juce::Logger::writeToLog("Found MIDI output: " + device.name);
        }
    }
    
    void processSynthesis(AudioBuffer<float>& buffer) {
        std::lock_guard<std::mutex> lock(synthMutex_);
        
        if (activeVoices_.empty()) return;
        
        const int numSamples = buffer.getNumSamples();
        const double sampleRate = currentSampleRate_;
        
        for (auto& [midiNote, voice] : activeVoices_) {
            if (!voice.isPlaying && voice.envelope <= 0.001) {
                continue; // Skip silent voices
            }
            
            for (int channel = 0; channel < buffer.getNumChannels(); ++channel) {
                auto* channelData = buffer.getWritePointer(channel);
                
                for (int sample = 0; sample < numSamples; ++sample) {
                    // Generate waveform based on type
                    double waveValue = generateWaveform(voice.phase, currentOscillatorType_);
                    
                    // Apply envelope
                    if (voice.isPlaying) {
                        voice.envelope = std::min(1.0, voice.envelope + 0.001); // Simple attack
                    } else {
                        voice.envelope = std::max(0.0, voice.envelope - 0.001); // Simple release
                    }
                    
                    // Apply to buffer
                    channelData[sample] += static_cast<float>(waveValue * voice.velocity * voice.envelope * 0.3);
                    
                    // Update phase
                    voice.phase += voice.frequency / sampleRate;
                    if (voice.phase >= 1.0) voice.phase -= 1.0;
                }
            }
        }
        
        // Remove finished voices
        auto it = activeVoices_.begin();
        while (it != activeVoices_.end()) {
            if (!it->second.isPlaying && it->second.envelope <= 0.001) {
                it = activeVoices_.erase(it);
            } else {
                ++it;
            }
        }
    }
    
    double generateWaveform(double phase, const std::string& type) {
        if (type == "sine") {
            return std::sin(phase * 2.0 * MathConstants<double>::pi);
        } else if (type == "square") {
            return phase < 0.5 ? 1.0 : -1.0;
        } else if (type == "sawtooth") {
            return 2.0 * phase - 1.0;
        } else if (type == "triangle") {
            return phase < 0.5 ? 4.0 * phase - 1.0 : 3.0 - 4.0 * phase;
        } else if (type == "noise") {
            return random_.nextFloat() * 2.0 - 1.0;
        }
        return 0.0;
    }
    
    void applyEffects(AudioBuffer<float>& buffer) {
        // Apply reverb
        if (reverbEnabled_) {
            if (buffer.getNumChannels() == 2) {
                reverb_->processStereo(buffer.getWritePointer(0), buffer.getWritePointer(1), buffer.getNumSamples());
            } else if (buffer.getNumChannels() == 1) {
                reverb_->processMono(buffer.getWritePointer(0), buffer.getNumSamples());
            }
        }
    }
    
    void updateAudioLevels(const float* const* inputChannelData,
                          float* const* outputChannelData,
                          int numInputChannels,
                          int numOutputChannels,
                          int numSamples) {
        
        // Calculate input level
        float inputPeak = 0.0f;
        for (int channel = 0; channel < numInputChannels; ++channel) {
            if (inputChannelData[channel] != nullptr) {
                auto range = FloatVectorOperations::findMinAndMax(inputChannelData[channel], numSamples);
                inputPeak = std::max(inputPeak, std::max(std::abs(range.getStart()), std::abs(range.getEnd())));
            }
        }
        
        // Calculate output level
        float outputPeak = 0.0f;
        for (int channel = 0; channel < numOutputChannels; ++channel) {
            if (outputChannelData[channel] != nullptr) {
                auto range = FloatVectorOperations::findMinAndMax(outputChannelData[channel], numSamples);
                outputPeak = std::max(outputPeak, std::max(std::abs(range.getStart()), std::abs(range.getEnd())));
            }
        }
        
        // Store levels (with smoothing)
        inputLevel_.store(inputLevel_.load() * 0.9 + inputPeak * 0.1);
        outputLevel_.store(outputLevel_.load() * 0.9 + outputPeak * 0.1);
    }
    
    void updateSpectralAnalysis(const AudioBuffer<float>& buffer) {
        if (buffer.getNumChannels() > 0) {
            // Simple FFT analysis (this would typically use JUCE's FFT classes)
            std::lock_guard<std::mutex> lock(spectralMutex_);
            
            // For demonstration, create dummy spectral data
            lastSpectralData_.resize(512);
            for (size_t i = 0; i < lastSpectralData_.size(); ++i) {
                lastSpectralData_[i] = random_.nextFloat() * 0.1; // Placeholder
            }
        }
    }
    
    void levelMonitorLoop() {
        while (processing_) {
            std::this_thread::sleep_for(std::chrono::milliseconds(33)); // ~30 FPS
            
            // Trigger callbacks if needed
            // This would be where you'd call the Dart callbacks
        }
    }
    
    // Core components
    std::unique_ptr<AudioDeviceManager> audioDeviceManager_;
    std::unique_ptr<AudioFormatManager> formatManager_;
    std::unique_ptr<Reverb> reverb_;
    
    // State
    std::atomic<bool> initialized_{false};
    std::atomic<bool> processing_{false};
    std::atomic<double> inputLevel_{0.0};
    std::atomic<double> outputLevel_{0.0};
    double currentSampleRate_ = 44100.0;
    int currentBufferSize_ = 512;
    
    // Synthesis
    std::mutex synthMutex_;
    std::map<int, SynthVoice> activeVoices_;
    std::string currentOscillatorType_ = "sine";
    Random random_;
    
    // Effects
    bool reverbEnabled_ = false;
    
    // MIDI
    std::map<String, std::unique_ptr<MidiInput>> midiInputs_;
    std::map<String, std::unique_ptr<MidiOutput>> midiOutputs_;
    
    // Analysis
    std::mutex spectralMutex_;
    std::vector<double> lastSpectralData_;
    dsp::FFT spectralAnalyzer_;
    
    // Threading
    std::thread levelMonitorThread_;
};

// JuceAudioEngine implementation
JuceAudioEngine& JuceAudioEngine::getInstance() {
    static JuceAudioEngine instance;
    return instance;
}

JuceAudioEngine::JuceAudioEngine() : pImpl_(std::make_unique<Impl>()) {}

JuceAudioEngine::~JuceAudioEngine() = default;

bool JuceAudioEngine::initialize() {
    bool result = pImpl_->initialize();
    initialized_ = result;
    return result;
}

void JuceAudioEngine::shutdown() {
    pImpl_->shutdown();
    initialized_ = false;
    processing_ = false;
}

std::vector<std::string> JuceAudioEngine::getAudioDevices() {
    return pImpl_->getAudioDevices();
}

bool JuceAudioEngine::setAudioDevice(const std::string& deviceName) {
    return pImpl_->setAudioDevice(deviceName);
}

void JuceAudioEngine::setSampleRate(double sampleRate) {
    currentSampleRate_ = sampleRate;
    pImpl_->setSampleRate(sampleRate);
}

void JuceAudioEngine::setBufferSize(int bufferSize) {
    currentBufferSize_ = bufferSize;
    pImpl_->setBufferSize(bufferSize);
}

void JuceAudioEngine::startAudioProcessing() {
    pImpl_->startProcessing();
    processing_ = true;
}

void JuceAudioEngine::stopAudioProcessing() {
    pImpl_->stopProcessing();
    processing_ = false;
}

void JuceAudioEngine::playNote(int midiNote, double velocity) {
    pImpl_->playNote(midiNote, velocity);
}

void JuceAudioEngine::stopNote(int midiNote) {
    pImpl_->stopNote(midiNote);
}

void JuceAudioEngine::setOscillatorType(const std::string& type) {
    pImpl_->setOscillatorType(type);
}

std::vector<double> JuceAudioEngine::getSpectralData() {
    return pImpl_->getSpectralData();
}

double JuceAudioEngine::getInputLevel() {
    return pImpl_->getInputLevel();
}

double JuceAudioEngine::getOutputLevel() {
    return pImpl_->getOutputLevel();
}

// C interface implementation
extern "C" {
    bool juce_audio_initialize() {
        return JuceAudioEngine::getInstance().initialize();
    }
    
    void juce_audio_shutdown() {
        JuceAudioEngine::getInstance().shutdown();
    }
    
    bool juce_audio_is_initialized() {
        return JuceAudioEngine::getInstance().isInitialized();
    }
    
    void juce_audio_start_processing() {
        JuceAudioEngine::getInstance().startAudioProcessing();
    }
    
    void juce_audio_stop_processing() {
        JuceAudioEngine::getInstance().stopAudioProcessing();
    }
    
    bool juce_audio_is_processing() {
        return JuceAudioEngine::getInstance().isProcessing();
    }
    
    void juce_audio_play_note(int midiNote, double velocity) {
        JuceAudioEngine::getInstance().playNote(midiNote, velocity);
    }
    
    void juce_audio_stop_note(int midiNote) {
        JuceAudioEngine::getInstance().stopNote(midiNote);
    }
    
    void juce_audio_set_oscillator_type(const char* type) {
        JuceAudioEngine::getInstance().setOscillatorType(std::string(type));
    }
    
    double juce_audio_get_input_level() {
        return JuceAudioEngine::getInstance().getInputLevel();
    }
    
    double juce_audio_get_output_level() {
        return JuceAudioEngine::getInstance().getOutputLevel();
    }
} 