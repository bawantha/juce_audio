#import "JuceAudioPlugin.h"
#include "../../native/include/juce_audio_engine.h"
#include <vector>
#include <string>

@implementation JuceAudioPlugin

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
    FlutterMethodChannel* channel = [FlutterMethodChannel
                                     methodChannelWithName:@"juce_audio"
                                     binaryMessenger:[registrar messenger]];
    JuceAudioPlugin* instance = [[JuceAudioPlugin alloc] init];
    [registrar addMethodCallDelegate:instance channel:channel];
}

- (void)handleMethodCall:(FlutterMethodCall*)call result:(FlutterResult)result {
    NSString* method = call.method;
    
    if ([@"getPlatformVersion" isEqualToString:method]) {
        result([@"iOS " stringByAppendingString:[[UIDevice currentDevice] systemVersion]]);
        
    // Core Engine Methods
    } else if ([@"initialize" isEqualToString:method]) {
        NSNumber* success = [self nativeInitialize];
        result(success);
        
    } else if ([@"shutdown" isEqualToString:method]) {
        [self nativeShutdown];
        result(nil);
        
    } else if ([@"isInitialized" isEqualToString:method]) {
        NSNumber* initialized = [self nativeIsInitialized];
        result(initialized);
        
    // Audio Device Management
    } else if ([@"getAudioDevices" isEqualToString:method]) {
        NSArray<NSString *>* devices = [self nativeGetAudioDevices];
        result(devices);
        
    } else if ([@"setAudioDevice" isEqualToString:method]) {
        NSString* deviceName = call.arguments[@"deviceName"];
        NSNumber* success = [self nativeSetAudioDevice:deviceName];
        result(success);
        
    } else if ([@"setSampleRate" isEqualToString:method]) {
        NSNumber* sampleRate = call.arguments[@"sampleRate"];
        [self nativeSetSampleRate:sampleRate];
        result(nil);
        
    } else if ([@"setBufferSize" isEqualToString:method]) {
        NSNumber* bufferSize = call.arguments[@"bufferSize"];
        [self nativeSetBufferSize:bufferSize];
        result(nil);
        
    // Audio Processing
    } else if ([@"startAudioProcessing" isEqualToString:method]) {
        [self nativeStartAudioProcessing];
        result(nil);
        
    } else if ([@"stopAudioProcessing" isEqualToString:method]) {
        [self nativeStopAudioProcessing];
        result(nil);
        
    // MIDI Methods
    } else if ([@"getMidiInputDevices" isEqualToString:method]) {
        NSArray<NSString *>* devices = [self nativeGetMidiInputDevices];
        result(devices);
        
    } else if ([@"getMidiOutputDevices" isEqualToString:method]) {
        NSArray<NSString *>* devices = [self nativeGetMidiOutputDevices];
        result(devices);
        
    } else if ([@"openMidiInput" isEqualToString:method]) {
        NSString* deviceName = call.arguments[@"deviceName"];
        NSNumber* success = [self nativeOpenMidiInput:deviceName];
        result(success);
        
    } else if ([@"openMidiOutput" isEqualToString:method]) {
        NSString* deviceName = call.arguments[@"deviceName"];
        NSNumber* success = [self nativeOpenMidiOutput:deviceName];
        result(success);
        
    } else if ([@"sendMidiMessage" isEqualToString:method]) {
        NSArray<NSNumber *>* message = call.arguments[@"message"];
        [self nativeSendMidiMessage:message];
        result(nil);
        
    // Audio File I/O
    } else if ([@"loadAudioFile" isEqualToString:method]) {
        NSString* filePath = call.arguments[@"filePath"];
        NSNumber* success = [self nativeLoadAudioFile:filePath];
        result(success);
        
    } else if ([@"saveAudioFile" isEqualToString:method]) {
        NSString* filePath = call.arguments[@"filePath"];
        NSString* format = call.arguments[@"format"];
        NSNumber* success = [self nativeSaveAudioFile:filePath format:format];
        result(success);
        
    // Effects Processing
    } else if ([@"addReverbEffect" isEqualToString:method]) {
        NSDictionary* parameters = call.arguments;
        [self nativeAddReverbEffect:parameters];
        result(nil);
        
    } else if ([@"addDelayEffect" isEqualToString:method]) {
        NSDictionary* parameters = call.arguments;
        [self nativeAddDelayEffect:parameters];
        result(nil);
        
    } else if ([@"addDistortionEffect" isEqualToString:method]) {
        NSDictionary* parameters = call.arguments;
        [self nativeAddDistortionEffect:parameters];
        result(nil);
        
    } else if ([@"removeEffect" isEqualToString:method]) {
        NSString* effectId = call.arguments[@"effectId"];
        [self nativeRemoveEffect:effectId];
        result(nil);
        
    // Synthesis
    } else if ([@"playNote" isEqualToString:method]) {
        NSNumber* midiNote = call.arguments[@"midiNote"];
        NSNumber* velocity = call.arguments[@"velocity"];
        [self nativePlayNote:midiNote velocity:velocity];
        result(nil);
        
    } else if ([@"stopNote" isEqualToString:method]) {
        NSNumber* midiNote = call.arguments[@"midiNote"];
        [self nativeStopNote:midiNote];
        result(nil);
        
    } else if ([@"setOscillatorType" isEqualToString:method]) {
        NSString* type = call.arguments[@"type"];
        [self nativeSetOscillatorType:type];
        result(nil);
        
    // Audio Analysis
    } else if ([@"getSpectralData" isEqualToString:method]) {
        NSArray<NSNumber *>* spectralData = [self nativeGetSpectralData];
        result(spectralData);
        
    } else if ([@"getInputLevel" isEqualToString:method]) {
        NSNumber* level = [self nativeGetInputLevel];
        result(level);
        
    } else if ([@"getOutputLevel" isEqualToString:method]) {
        NSNumber* level = [self nativeGetOutputLevel];
        result(level);
        
    } else {
        result(FlutterMethodNotImplemented);
    }
}

#pragma mark - Native Implementation

// Utility function to convert NSString to std::string
std::string nsStringToStdString(NSString* nsStr) {
    return nsStr ? std::string([nsStr UTF8String]) : std::string();
}

// Utility function to convert std::string to NSString
NSString* stdStringToNSString(const std::string& stdStr) {
    return [NSString stringWithUTF8String:stdStr.c_str()];
}

// Utility function to convert std::vector<std::string> to NSArray<NSString *>
NSArray<NSString *>* stdStringVectorToNSArray(const std::vector<std::string>& vec) {
    NSMutableArray<NSString *>* array = [[NSMutableArray alloc] init];
    for (const auto& str : vec) {
        [array addObject:stdStringToNSString(str)];
    }
    return [array copy];
}

// Utility function to convert NSArray<NSNumber *> to std::vector<int>
std::vector<int> nsNumberArrayToIntVector(NSArray<NSNumber *>* array) {
    std::vector<int> result;
    for (NSNumber* number in array) {
        result.push_back([number intValue]);
    }
    return result;
}

// Core engine methods
- (NSNumber *)nativeInitialize {
    @try {
        bool success = JuceAudioEngine::getInstance().initialize();
        NSLog(@"JUCE Audio Engine initialized: %@", success ? @"YES" : @"NO");
        return @(success);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeInitialize: %@", exception.reason);
        return @(NO);
    }
}

- (void)nativeShutdown {
    @try {
        JuceAudioEngine::getInstance().shutdown();
        NSLog(@"JUCE Audio Engine shutdown");
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeShutdown: %@", exception.reason);
    }
}

- (NSNumber *)nativeIsInitialized {
    @try {
        bool initialized = JuceAudioEngine::getInstance().isInitialized();
        return @(initialized);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeIsInitialized: %@", exception.reason);
        return @(NO);
    }
}

// Audio device management
- (NSArray<NSString *> *)nativeGetAudioDevices {
    @try {
        auto devices = JuceAudioEngine::getInstance().getAudioDevices();
        return stdStringVectorToNSArray(devices);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeGetAudioDevices: %@", exception.reason);
        return @[];
    }
}

- (NSNumber *)nativeSetAudioDevice:(NSString *)deviceName {
    @try {
        std::string name = nsStringToStdString(deviceName);
        bool success = JuceAudioEngine::getInstance().setAudioDevice(name);
        return @(success);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeSetAudioDevice: %@", exception.reason);
        return @(NO);
    }
}

- (void)nativeSetSampleRate:(NSNumber *)sampleRate {
    @try {
        double rate = [sampleRate doubleValue];
        JuceAudioEngine::getInstance().setSampleRate(rate);
        NSLog(@"Sample rate set to: %f", rate);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeSetSampleRate: %@", exception.reason);
    }
}

- (void)nativeSetBufferSize:(NSNumber *)bufferSize {
    @try {
        int size = [bufferSize intValue];
        JuceAudioEngine::getInstance().setBufferSize(size);
        NSLog(@"Buffer size set to: %d", size);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeSetBufferSize: %@", exception.reason);
    }
}

// Audio processing control
- (void)nativeStartAudioProcessing {
    @try {
        JuceAudioEngine::getInstance().startAudioProcessing();
        NSLog(@"Audio processing started");
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeStartAudioProcessing: %@", exception.reason);
    }
}

- (void)nativeStopAudioProcessing {
    @try {
        JuceAudioEngine::getInstance().stopAudioProcessing();
        NSLog(@"Audio processing stopped");
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeStopAudioProcessing: %@", exception.reason);
    }
}

// MIDI functionality
- (NSArray<NSString *> *)nativeGetMidiInputDevices {
    @try {
        auto devices = JuceAudioEngine::getInstance().getMidiInputDevices();
        return stdStringVectorToNSArray(devices);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeGetMidiInputDevices: %@", exception.reason);
        return @[];
    }
}

- (NSArray<NSString *> *)nativeGetMidiOutputDevices {
    @try {
        auto devices = JuceAudioEngine::getInstance().getMidiOutputDevices();
        return stdStringVectorToNSArray(devices);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeGetMidiOutputDevices: %@", exception.reason);
        return @[];
    }
}

- (NSNumber *)nativeOpenMidiInput:(NSString *)deviceName {
    @try {
        std::string name = nsStringToStdString(deviceName);
        bool success = JuceAudioEngine::getInstance().openMidiInput(name);
        return @(success);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeOpenMidiInput: %@", exception.reason);
        return @(NO);
    }
}

- (NSNumber *)nativeOpenMidiOutput:(NSString *)deviceName {
    @try {
        std::string name = nsStringToStdString(deviceName);
        bool success = JuceAudioEngine::getInstance().openMidiOutput(name);
        return @(success);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeOpenMidiOutput: %@", exception.reason);
        return @(NO);
    }
}

- (void)nativeSendMidiMessage:(NSArray<NSNumber *> *)message {
    @try {
        auto messageVector = nsNumberArrayToIntVector(message);
        JuceAudioEngine::getInstance().sendMidiMessage(messageVector);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeSendMidiMessage: %@", exception.reason);
    }
}

// Audio file I/O
- (NSNumber *)nativeLoadAudioFile:(NSString *)filePath {
    @try {
        std::string path = nsStringToStdString(filePath);
        bool success = JuceAudioEngine::getInstance().loadAudioFile(path);
        NSLog(@"Load audio file %@: %@", filePath, success ? @"SUCCESS" : @"FAILED");
        return @(success);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeLoadAudioFile: %@", exception.reason);
        return @(NO);
    }
}

- (NSNumber *)nativeSaveAudioFile:(NSString *)filePath format:(NSString *)format {
    @try {
        std::string path = nsStringToStdString(filePath);
        std::string formatStr = nsStringToStdString(format);
        bool success = JuceAudioEngine::getInstance().saveAudioFile(path, formatStr);
        NSLog(@"Save audio file %@ (%@): %@", filePath, format, success ? @"SUCCESS" : @"FAILED");
        return @(success);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeSaveAudioFile: %@", exception.reason);
        return @(NO);
    }
}

// Effects processing
- (void)nativeAddReverbEffect:(NSDictionary<NSString *, NSNumber *> *)parameters {
    @try {
        // Convert NSDictionary to std::map
        std::map<std::string, double> paramMap;
        for (NSString* key in parameters) {
            std::string keyStr = nsStringToStdString(key);
            double value = [parameters[key] doubleValue];
            paramMap[keyStr] = value;
        }
        
        JuceAudioEngine::getInstance().addReverbEffect(paramMap);
        NSLog(@"Reverb effect added");
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeAddReverbEffect: %@", exception.reason);
    }
}

- (void)nativeAddDelayEffect:(NSDictionary<NSString *, NSNumber *> *)parameters {
    @try {
        std::map<std::string, double> paramMap;
        for (NSString* key in parameters) {
            std::string keyStr = nsStringToStdString(key);
            double value = [parameters[key] doubleValue];
            paramMap[keyStr] = value;
        }
        
        JuceAudioEngine::getInstance().addDelayEffect(paramMap);
        NSLog(@"Delay effect added");
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeAddDelayEffect: %@", exception.reason);
    }
}

- (void)nativeAddDistortionEffect:(NSDictionary<NSString *, NSNumber *> *)parameters {
    @try {
        std::map<std::string, double> paramMap;
        for (NSString* key in parameters) {
            std::string keyStr = nsStringToStdString(key);
            double value = [parameters[key] doubleValue];
            paramMap[keyStr] = value;
        }
        
        JuceAudioEngine::getInstance().addDistortionEffect(paramMap);
        NSLog(@"Distortion effect added");
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeAddDistortionEffect: %@", exception.reason);
    }
}

- (void)nativeRemoveEffect:(NSString *)effectId {
    @try {
        std::string id = nsStringToStdString(effectId);
        JuceAudioEngine::getInstance().removeEffect(id);
        NSLog(@"Effect removed: %@", effectId);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeRemoveEffect: %@", exception.reason);
    }
}

// Synthesis
- (void)nativePlayNote:(NSNumber *)midiNote velocity:(NSNumber *)velocity {
    @try {
        int note = [midiNote intValue];
        double vel = [velocity doubleValue];
        JuceAudioEngine::getInstance().playNote(note, vel);
        NSLog(@"Playing note: %d, velocity: %f", note, vel);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativePlayNote: %@", exception.reason);
    }
}

- (void)nativeStopNote:(NSNumber *)midiNote {
    @try {
        int note = [midiNote intValue];
        JuceAudioEngine::getInstance().stopNote(note);
        NSLog(@"Stopping note: %d", note);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeStopNote: %@", exception.reason);
    }
}

- (void)nativeSetOscillatorType:(NSString *)type {
    @try {
        std::string typeStr = nsStringToStdString(type);
        JuceAudioEngine::getInstance().setOscillatorType(typeStr);
        NSLog(@"Oscillator type set to: %@", type);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeSetOscillatorType: %@", exception.reason);
    }
}

// Audio analysis
- (NSArray<NSNumber *> *)nativeGetSpectralData {
    @try {
        auto spectralData = JuceAudioEngine::getInstance().getSpectralData();
        NSMutableArray<NSNumber *>* result = [[NSMutableArray alloc] init];
        
        for (double value : spectralData) {
            [result addObject:@(value)];
        }
        
        return [result copy];
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeGetSpectralData: %@", exception.reason);
        return @[];
    }
}

- (NSNumber *)nativeGetInputLevel {
    @try {
        double level = JuceAudioEngine::getInstance().getInputLevel();
        return @(level);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeGetInputLevel: %@", exception.reason);
        return @(0.0);
    }
}

- (NSNumber *)nativeGetOutputLevel {
    @try {
        double level = JuceAudioEngine::getInstance().getOutputLevel();
        return @(level);
    } @catch (NSException *exception) {
        NSLog(@"Exception in nativeGetOutputLevel: %@", exception.reason);
        return @(0.0);
    }
}

@end 