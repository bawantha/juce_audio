#pragma once

#include <memory>
#include <vector>
#include <string>
#include <functional>
#include <map>

// Forward declarations for JUCE classes to avoid including full headers here
namespace juce {
    class AudioDeviceManager;
    class AudioProcessor;
    class MidiInputCallback;
    class MidiInput;
    class MidiOutput;
    class AudioFormatManager;
    class Reverb;
    class IIRFilter;
    class Random;
}

class JuceAudioEngine {
public:
    // Singleton pattern
    static JuceAudioEngine& getInstance();
    
    // Core engine lifecycle
    bool initialize();
    void shutdown();
    bool isInitialized() const { return initialized_; }
    
    // Audio device management
    std::vector<std::string> getAudioDevices();
    bool setAudioDevice(const std::string& deviceName);
    void setSampleRate(double sampleRate);
    void setBufferSize(int bufferSize);
    double getCurrentSampleRate() const { return currentSampleRate_; }
    int getCurrentBufferSize() const { return currentBufferSize_; }
    
    // Audio processing
    void startAudioProcessing();
    void stopAudioProcessing();
    bool isProcessing() const { return processing_; }
    
    // MIDI functionality
    std::vector<std::string> getMidiInputDevices();
    std::vector<std::string> getMidiOutputDevices();
    bool openMidiInput(const std::string& deviceName);
    bool openMidiOutput(const std::string& deviceName);
    void sendMidiMessage(const std::vector<int>& message);
    
    // Audio file I/O
    bool loadAudioFile(const std::string& filePath);
    bool saveAudioFile(const std::string& filePath, const std::string& format);
    
    // Effects processing
    void addReverbEffect(const std::map<std::string, double>& parameters);
    void addDelayEffect(const std::map<std::string, double>& parameters);
    void addDistortionEffect(const std::map<std::string, double>& parameters);
    void removeEffect(const std::string& effectId);
    
    // Synthesis
    void playNote(int midiNote, double velocity);
    void stopNote(int midiNote);
    void setOscillatorType(const std::string& type);
    
    // Audio analysis
    std::vector<double> getSpectralData();
    double getInputLevel();
    double getOutputLevel();
    
    // Callbacks for real-time data
    void setLevelCallback(std::function<void(double, double)> callback);
    void setSpectralCallback(std::function<void(const std::vector<double>&)> callback);

private:
    JuceAudioEngine();
    ~JuceAudioEngine();
    
    // Prevent copying
    JuceAudioEngine(const JuceAudioEngine&) = delete;
    JuceAudioEngine& operator=(const JuceAudioEngine&) = delete;
    
    // Internal implementation
    class Impl;
    std::unique_ptr<Impl> pImpl_;
    
    // State tracking
    bool initialized_ = false;
    bool processing_ = false;
    double currentSampleRate_ = 44100.0;
    int currentBufferSize_ = 512;
    
    // Callbacks
    std::function<void(double, double)> levelCallback_;
    std::function<void(const std::vector<double>&)> spectralCallback_;
};

// C interface for JNI/FFI binding
extern "C" {
    // Engine lifecycle
    bool juce_audio_initialize();
    void juce_audio_shutdown();
    bool juce_audio_is_initialized();
    
    // Audio device management
    int juce_audio_get_device_count();
    const char* juce_audio_get_device_name(int index);
    bool juce_audio_set_device(const char* deviceName);
    void juce_audio_set_sample_rate(double sampleRate);
    void juce_audio_set_buffer_size(int bufferSize);
    
    // Audio processing
    void juce_audio_start_processing();
    void juce_audio_stop_processing();
    bool juce_audio_is_processing();
    
    // MIDI
    int juce_audio_get_midi_input_count();
    int juce_audio_get_midi_output_count();
    const char* juce_audio_get_midi_input_name(int index);
    const char* juce_audio_get_midi_output_name(int index);
    bool juce_audio_open_midi_input(const char* deviceName);
    bool juce_audio_open_midi_output(const char* deviceName);
    void juce_audio_send_midi_message(const int* message, int length);
    
    // Audio file I/O
    bool juce_audio_load_file(const char* filePath);
    bool juce_audio_save_file(const char* filePath, const char* format);
    
    // Effects
    void juce_audio_add_reverb(double roomSize, double damping, double wetLevel, double dryLevel);
    void juce_audio_add_delay(double delayTime, double feedback, double wetLevel);
    void juce_audio_add_distortion(double drive, double tone, double outputLevel);
    void juce_audio_remove_effect(const char* effectId);
    
    // Synthesis
    void juce_audio_play_note(int midiNote, double velocity);
    void juce_audio_stop_note(int midiNote);
    void juce_audio_set_oscillator_type(const char* type);
    
    // Audio analysis
    int juce_audio_get_spectral_data(double* buffer, int maxLength);
    double juce_audio_get_input_level();
    double juce_audio_get_output_level();
} 