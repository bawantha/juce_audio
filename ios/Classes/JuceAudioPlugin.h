#import <Flutter/Flutter.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JuceAudioPlugin : NSObject<FlutterPlugin>

// Core engine methods
- (NSNumber *)nativeInitialize;
- (void)nativeShutdown;
- (NSNumber *)nativeIsInitialized;

// Audio device management
- (NSArray<NSString *> *)nativeGetAudioDevices;
- (NSNumber *)nativeSetAudioDevice:(NSString *)deviceName;
- (void)nativeSetSampleRate:(NSNumber *)sampleRate;
- (void)nativeSetBufferSize:(NSNumber *)bufferSize;

// Audio processing control
- (void)nativeStartAudioProcessing;
- (void)nativeStopAudioProcessing;

// MIDI functionality
- (NSArray<NSString *> *)nativeGetMidiInputDevices;
- (NSArray<NSString *> *)nativeGetMidiOutputDevices;
- (NSNumber *)nativeOpenMidiInput:(NSString *)deviceName;
- (NSNumber *)nativeOpenMidiOutput:(NSString *)deviceName;
- (void)nativeSendMidiMessage:(NSArray<NSNumber *> *)message;

// Audio file I/O
- (NSNumber *)nativeLoadAudioFile:(NSString *)filePath;
- (NSNumber *)nativeSaveAudioFile:(NSString *)filePath format:(NSString *)format;

// Effects processing
- (void)nativeAddReverbEffect:(NSDictionary<NSString *, NSNumber *> *)parameters;
- (void)nativeAddDelayEffect:(NSDictionary<NSString *, NSNumber *> *)parameters;
- (void)nativeAddDistortionEffect:(NSDictionary<NSString *, NSNumber *> *)parameters;
- (void)nativeRemoveEffect:(NSString *)effectId;

// Synthesis
- (void)nativePlayNote:(NSNumber *)midiNote velocity:(NSNumber *)velocity;
- (void)nativeStopNote:(NSNumber *)midiNote;
- (void)nativeSetOscillatorType:(NSString *)type;

// Audio analysis
- (NSArray<NSNumber *> *)nativeGetSpectralData;
- (NSNumber *)nativeGetInputLevel;
- (NSNumber *)nativeGetOutputLevel;

@end

NS_ASSUME_NONNULL_END 