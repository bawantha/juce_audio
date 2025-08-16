#include <jni.h>
#include <android/log.h>
#include "../include/juce_audio_engine.h"
#include <string>
#include <vector>

#define LOG_TAG "JuceAudioJNI"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

// JNI utility functions
std::string jstringToString(JNIEnv* env, jstring jstr) {
    if (!jstr) return "";
    
    const char* cstr = env->GetStringUTFChars(jstr, nullptr);
    std::string result(cstr);
    env->ReleaseStringUTFChars(jstr, cstr);
    return result;
}

jstring stringToJstring(JNIEnv* env, const std::string& str) {
    return env->NewStringUTF(str.c_str());
}

jobjectArray stringVectorToJarray(JNIEnv* env, const std::vector<std::string>& vec) {
    jclass stringClass = env->FindClass("java/lang/String");
    jobjectArray array = env->NewObjectArray(vec.size(), stringClass, nullptr);
    
    for (size_t i = 0; i < vec.size(); ++i) {
        jstring jstr = env->NewStringUTF(vec[i].c_str());
        env->SetObjectArrayElement(array, i, jstr);
        env->DeleteLocalRef(jstr);
    }
    
    return array;
}

std::vector<int> jintArrayToVector(JNIEnv* env, jintArray array) {
    std::vector<int> result;
    if (!array) return result;
    
    jsize length = env->GetArrayLength(array);
    jint* elements = env->GetIntArrayElements(array, nullptr);
    
    result.assign(elements, elements + length);
    
    env->ReleaseIntArrayElements(array, elements, JNI_ABORT);
    return result;
}

extern "C" {

// Core engine lifecycle
JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeInitialize(JNIEnv* env, jobject /* this */) {
    LOGI("Initializing JUCE audio engine");
    try {
        bool result = JuceAudioEngine::getInstance().initialize();
        LOGI("JUCE audio engine initialized: %s", result ? "success" : "failed");
        return result;
    } catch (const std::exception& e) {
        LOGE("Exception in nativeInitialize: %s", e.what());
        return false;
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeShutdown(JNIEnv* env, jobject /* this */) {
    LOGI("Shutting down JUCE audio engine");
    try {
        JuceAudioEngine::getInstance().shutdown();
        LOGI("JUCE audio engine shutdown complete");
    } catch (const std::exception& e) {
        LOGE("Exception in nativeShutdown: %s", e.what());
    }
}

JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeIsInitialized(JNIEnv* env, jobject /* this */) {
    try {
        return JuceAudioEngine::getInstance().isInitialized();
    } catch (const std::exception& e) {
        LOGE("Exception in nativeIsInitialized: %s", e.what());
        return false;
    }
}

// Audio device management
JNIEXPORT jobjectArray JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeGetAudioDevices(JNIEnv* env, jobject /* this */) {
    try {
        auto devices = JuceAudioEngine::getInstance().getAudioDevices();
        return stringVectorToJarray(env, devices);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeGetAudioDevices: %s", e.what());
        return env->NewObjectArray(0, env->FindClass("java/lang/String"), nullptr);
    }
}

JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeSetAudioDevice(JNIEnv* env, jobject /* this */, jstring deviceName) {
    try {
        std::string name = jstringToString(env, deviceName);
        return JuceAudioEngine::getInstance().setAudioDevice(name);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeSetAudioDevice: %s", e.what());
        return false;
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeSetSampleRate(JNIEnv* env, jobject /* this */, jdouble sampleRate) {
    try {
        JuceAudioEngine::getInstance().setSampleRate(sampleRate);
        LOGI("Sample rate set to: %f", sampleRate);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeSetSampleRate: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeSetBufferSize(JNIEnv* env, jobject /* this */, jint bufferSize) {
    try {
        JuceAudioEngine::getInstance().setBufferSize(bufferSize);
        LOGI("Buffer size set to: %d", bufferSize);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeSetBufferSize: %s", e.what());
    }
}

// Audio processing control
JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeStartAudioProcessing(JNIEnv* env, jobject /* this */) {
    try {
        JuceAudioEngine::getInstance().startAudioProcessing();
        LOGI("Audio processing started");
    } catch (const std::exception& e) {
        LOGE("Exception in nativeStartAudioProcessing: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeStopAudioProcessing(JNIEnv* env, jobject /* this */) {
    try {
        JuceAudioEngine::getInstance().stopAudioProcessing();
        LOGI("Audio processing stopped");
    } catch (const std::exception& e) {
        LOGE("Exception in nativeStopAudioProcessing: %s", e.what());
    }
}

// MIDI functionality
JNIEXPORT jobjectArray JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeGetMidiInputDevices(JNIEnv* env, jobject /* this */) {
    try {
        auto devices = JuceAudioEngine::getInstance().getMidiInputDevices();
        return stringVectorToJarray(env, devices);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeGetMidiInputDevices: %s", e.what());
        return env->NewObjectArray(0, env->FindClass("java/lang/String"), nullptr);
    }
}

JNIEXPORT jobjectArray JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeGetMidiOutputDevices(JNIEnv* env, jobject /* this */) {
    try {
        auto devices = JuceAudioEngine::getInstance().getMidiOutputDevices();
        return stringVectorToJarray(env, devices);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeGetMidiOutputDevices: %s", e.what());
        return env->NewObjectArray(0, env->FindClass("java/lang/String"), nullptr);
    }
}

JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeOpenMidiInput(JNIEnv* env, jobject /* this */, jstring deviceName) {
    try {
        std::string name = jstringToString(env, deviceName);
        return JuceAudioEngine::getInstance().openMidiInput(name);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeOpenMidiInput: %s", e.what());
        return false;
    }
}

JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeOpenMidiOutput(JNIEnv* env, jobject /* this */, jstring deviceName) {
    try {
        std::string name = jstringToString(env, deviceName);
        return JuceAudioEngine::getInstance().openMidiOutput(name);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeOpenMidiOutput: %s", e.what());
        return false;
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeSendMidiMessage(JNIEnv* env, jobject /* this */, jintArray message) {
    try {
        auto messageVector = jintArrayToVector(env, message);
        JuceAudioEngine::getInstance().sendMidiMessage(messageVector);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeSendMidiMessage: %s", e.what());
    }
}

// Audio file I/O
JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeLoadAudioFile(JNIEnv* env, jobject /* this */, jstring filePath) {
    try {
        std::string path = jstringToString(env, filePath);
        bool result = JuceAudioEngine::getInstance().loadAudioFile(path);
        LOGI("Load audio file %s: %s", path.c_str(), result ? "success" : "failed");
        return result;
    } catch (const std::exception& e) {
        LOGE("Exception in nativeLoadAudioFile: %s", e.what());
        return false;
    }
}

JNIEXPORT jboolean JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeSaveAudioFile(JNIEnv* env, jobject /* this */, jstring filePath, jstring format) {
    try {
        std::string path = jstringToString(env, filePath);
        std::string formatStr = jstringToString(env, format);
        bool result = JuceAudioEngine::getInstance().saveAudioFile(path, formatStr);
        LOGI("Save audio file %s (%s): %s", path.c_str(), formatStr.c_str(), result ? "success" : "failed");
        return result;
    } catch (const std::exception& e) {
        LOGE("Exception in nativeSaveAudioFile: %s", e.what());
        return false;
    }
}

// Effects processing
JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeAddReverbEffect(JNIEnv* env, jobject /* this */, jobject parameters) {
    try {
        // Convert Java Map to C++ map
        std::map<std::string, double> paramMap;
        
        // This is a simplified implementation - in production you'd properly parse the Java Map
        // For now, use default reverb parameters
        JuceAudioEngine::getInstance().addReverbEffect(paramMap);
        LOGI("Reverb effect added");
    } catch (const std::exception& e) {
        LOGE("Exception in nativeAddReverbEffect: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeAddDelayEffect(JNIEnv* env, jobject /* this */, jobject parameters) {
    try {
        std::map<std::string, double> paramMap;
        JuceAudioEngine::getInstance().addDelayEffect(paramMap);
        LOGI("Delay effect added");
    } catch (const std::exception& e) {
        LOGE("Exception in nativeAddDelayEffect: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeAddDistortionEffect(JNIEnv* env, jobject /* this */, jobject parameters) {
    try {
        std::map<std::string, double> paramMap;
        JuceAudioEngine::getInstance().addDistortionEffect(paramMap);
        LOGI("Distortion effect added");
    } catch (const std::exception& e) {
        LOGE("Exception in nativeAddDistortionEffect: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeRemoveEffect(JNIEnv* env, jobject /* this */, jstring effectId) {
    try {
        std::string id = jstringToString(env, effectId);
        JuceAudioEngine::getInstance().removeEffect(id);
        LOGI("Effect removed: %s", id.c_str());
    } catch (const std::exception& e) {
        LOGE("Exception in nativeRemoveEffect: %s", e.what());
    }
}

// Synthesis
JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativePlayNote(JNIEnv* env, jobject /* this */, jint midiNote, jdouble velocity) {
    try {
        JuceAudioEngine::getInstance().playNote(midiNote, velocity);
        LOGI("Playing note: %d, velocity: %f", midiNote, velocity);
    } catch (const std::exception& e) {
        LOGE("Exception in nativePlayNote: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeStopNote(JNIEnv* env, jobject /* this */, jint midiNote) {
    try {
        JuceAudioEngine::getInstance().stopNote(midiNote);
        LOGI("Stopping note: %d", midiNote);
    } catch (const std::exception& e) {
        LOGE("Exception in nativeStopNote: %s", e.what());
    }
}

JNIEXPORT void JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeSetOscillatorType(JNIEnv* env, jobject /* this */, jstring type) {
    try {
        std::string typeStr = jstringToString(env, type);
        JuceAudioEngine::getInstance().setOscillatorType(typeStr);
        LOGI("Oscillator type set to: %s", typeStr.c_str());
    } catch (const std::exception& e) {
        LOGE("Exception in nativeSetOscillatorType: %s", e.what());
    }
}

// Audio analysis
JNIEXPORT jdoubleArray JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeGetSpectralData(JNIEnv* env, jobject /* this */) {
    try {
        auto spectralData = JuceAudioEngine::getInstance().getSpectralData();
        
        jdoubleArray result = env->NewDoubleArray(spectralData.size());
        env->SetDoubleArrayRegion(result, 0, spectralData.size(), spectralData.data());
        
        return result;
    } catch (const std::exception& e) {
        LOGE("Exception in nativeGetSpectralData: %s", e.what());
        return env->NewDoubleArray(0);
    }
}

JNIEXPORT jdouble JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeGetInputLevel(JNIEnv* env, jobject /* this */) {
    try {
        return JuceAudioEngine::getInstance().getInputLevel();
    } catch (const std::exception& e) {
        LOGE("Exception in nativeGetInputLevel: %s", e.what());
        return 0.0;
    }
}

JNIEXPORT jdouble JNICALL
Java_com_juce_juce_1audio_JuceAudioPlugin_nativeGetOutputLevel(JNIEnv* env, jobject /* this */) {
    try {
        return JuceAudioEngine::getInstance().getOutputLevel();
    } catch (const std::exception& e) {
        LOGE("Exception in nativeGetOutputLevel: %s", e.what());
        return 0.0;
    }
}

// JNI library lifecycle
JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void* /* reserved */) {
    JNIEnv* env;
    if (vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
        return JNI_ERR;
    }

    LOGI("JuceAudioJNI library loaded");
    return JNI_VERSION_1_6;
}

JNIEXPORT void JNICALL JNI_OnUnload(JavaVM* /* vm */, void* /* reserved */) {
    LOGI("JuceAudioJNI library unloaded");
    
    // Cleanup the JUCE engine if still running
    try {
        if (JuceAudioEngine::getInstance().isInitialized()) {
            JuceAudioEngine::getInstance().shutdown();
        }
    } catch (const std::exception& e) {
        LOGE("Exception during JNI unload: %s", e.what());
    }
}

} // extern "C" 