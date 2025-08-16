package com.juce.juce_audio

import android.content.Context
import android.media.AudioManager
import android.media.AudioDeviceInfo
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** JuceAudioPlugin */
class JuceAudioPlugin: FlutterPlugin, MethodCallHandler {
  private lateinit var channel: MethodChannel
  private lateinit var context: Context
  private lateinit var audioManager: AudioManager
  
  // Native audio engine state
  private var isInitialized = false
  private var isProcessing = false
  
  // Audio device management
  private var currentDevice: String? = null
  private var currentSampleRate: Double = 44100.0
  private var currentBufferSize: Int = 512

  companion object {
    // Load native JUCE library
    init {
      try {
        System.loadLibrary("juce_audio_native")
      } catch (e: UnsatisfiedLinkError) {
        // Handle missing native library gracefully
        e.printStackTrace()
      }
    }
  }

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "juce_audio")
    channel.setMethodCallHandler(this)
    context = flutterPluginBinding.applicationContext
    audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    when (call.method) {
      "getPlatformVersion" -> {
        result.success("Android ${android.os.Build.VERSION.RELEASE}")
      }
      
      // Core Engine Methods
      "initialize" -> {
        try {
          isInitialized = nativeInitialize()
          result.success(isInitialized)
        } catch (e: Exception) {
          result.error("INIT_ERROR", "Failed to initialize JUCE audio engine", e.message)
        }
      }
      
      "shutdown" -> {
        try {
          if (isInitialized) {
            nativeShutdown()
            isInitialized = false
            isProcessing = false
          }
          result.success(null)
        } catch (e: Exception) {
          result.error("SHUTDOWN_ERROR", "Failed to shutdown JUCE audio engine", e.message)
        }
      }
      
      "isInitialized" -> {
        result.success(isInitialized)
      }
      
      // Audio Device Management
      "getAudioDevices" -> {
        try {
          val devices = getAvailableAudioDevices()
          result.success(devices)
        } catch (e: Exception) {
          result.error("DEVICE_ERROR", "Failed to get audio devices", e.message)
        }
      }
      
      "setAudioDevice" -> {
        val deviceName = call.argument<String>("deviceName")
        if (deviceName != null) {
          try {
            val success = setAudioDevice(deviceName)
            result.success(success)
          } catch (e: Exception) {
            result.error("DEVICE_SET_ERROR", "Failed to set audio device", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "Device name is required", null)
        }
      }
      
      "setSampleRate" -> {
        val sampleRate = call.argument<Double>("sampleRate")
        if (sampleRate != null) {
          try {
            nativeSetSampleRate(sampleRate)
            currentSampleRate = sampleRate
            result.success(null)
          } catch (e: Exception) {
            result.error("SAMPLE_RATE_ERROR", "Failed to set sample rate", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "Sample rate is required", null)
        }
      }
      
      "setBufferSize" -> {
        val bufferSize = call.argument<Int>("bufferSize")
        if (bufferSize != null) {
          try {
            nativeSetBufferSize(bufferSize)
            currentBufferSize = bufferSize
            result.success(null)
          } catch (e: Exception) {
            result.error("BUFFER_SIZE_ERROR", "Failed to set buffer size", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "Buffer size is required", null)
        }
      }
      
      // Audio Processing
      "startAudioProcessing" -> {
        try {
          if (isInitialized) {
            nativeStartAudioProcessing()
            isProcessing = true
          }
          result.success(null)
        } catch (e: Exception) {
          result.error("PROCESSING_ERROR", "Failed to start audio processing", e.message)
        }
      }
      
      "stopAudioProcessing" -> {
        try {
          if (isInitialized) {
            nativeStopAudioProcessing()
            isProcessing = false
          }
          result.success(null)
        } catch (e: Exception) {
          result.error("PROCESSING_ERROR", "Failed to stop audio processing", e.message)
        }
      }
      
      // MIDI Methods
      "getMidiInputDevices" -> {
        result.success(getMidiInputDevices())
      }
      
      "getMidiOutputDevices" -> {
        result.success(getMidiOutputDevices())
      }
      
      "openMidiInput" -> {
        val deviceName = call.argument<String>("deviceName")
        if (deviceName != null) {
          result.success(openMidiInput(deviceName))
        } else {
          result.error("INVALID_ARGS", "Device name is required", null)
        }
      }
      
      "openMidiOutput" -> {
        val deviceName = call.argument<String>("deviceName")
        if (deviceName != null) {
          result.success(openMidiOutput(deviceName))
        } else {
          result.error("INVALID_ARGS", "Device name is required", null)
        }
      }
      
      "sendMidiMessage" -> {
        val message = call.argument<List<Int>>("message")
        if (message != null) {
          try {
            nativeSendMidiMessage(message.toIntArray())
            result.success(null)
          } catch (e: Exception) {
            result.error("MIDI_ERROR", "Failed to send MIDI message", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "MIDI message is required", null)
        }
      }
      
      // Audio File I/O
      "loadAudioFile" -> {
        val filePath = call.argument<String>("filePath")
        if (filePath != null) {
          try {
            val success = nativeLoadAudioFile(filePath)
            result.success(success)
          } catch (e: Exception) {
            result.error("FILE_ERROR", "Failed to load audio file", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "File path is required", null)
        }
      }
      
      "saveAudioFile" -> {
        val filePath = call.argument<String>("filePath")
        val format = call.argument<String>("format")
        if (filePath != null && format != null) {
          try {
            val success = nativeSaveAudioFile(filePath, format)
            result.success(success)
          } catch (e: Exception) {
            result.error("FILE_ERROR", "Failed to save audio file", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "File path and format are required", null)
        }
      }
      
      // Effects Processing
      "addReverbEffect" -> {
        try {
          val parameters = call.arguments as? Map<String, Any>
          if (parameters != null) {
            nativeAddReverbEffect(parameters)
            result.success(null)
          } else {
            result.error("INVALID_ARGS", "Effect parameters are required", null)
          }
        } catch (e: Exception) {
          result.error("EFFECT_ERROR", "Failed to add reverb effect", e.message)
        }
      }
      
      "addDelayEffect" -> {
        try {
          val parameters = call.arguments as? Map<String, Any>
          if (parameters != null) {
            nativeAddDelayEffect(parameters)
            result.success(null)
          } else {
            result.error("INVALID_ARGS", "Effect parameters are required", null)
          }
        } catch (e: Exception) {
          result.error("EFFECT_ERROR", "Failed to add delay effect", e.message)
        }
      }
      
      "addDistortionEffect" -> {
        try {
          val parameters = call.arguments as? Map<String, Any>
          if (parameters != null) {
            nativeAddDistortionEffect(parameters)
            result.success(null)
          } else {
            result.error("INVALID_ARGS", "Effect parameters are required", null)
          }
        } catch (e: Exception) {
          result.error("EFFECT_ERROR", "Failed to add distortion effect", e.message)
        }
      }
      
      "removeEffect" -> {
        val effectId = call.argument<String>("effectId")
        if (effectId != null) {
          try {
            nativeRemoveEffect(effectId)
            result.success(null)
          } catch (e: Exception) {
            result.error("EFFECT_ERROR", "Failed to remove effect", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "Effect ID is required", null)
        }
      }
      
      // Synthesis
      "playNote" -> {
        val midiNote = call.argument<Int>("midiNote")
        val velocity = call.argument<Double>("velocity")
        if (midiNote != null && velocity != null) {
          try {
            nativePlayNote(midiNote, velocity)
            result.success(null)
          } catch (e: Exception) {
            result.error("SYNTH_ERROR", "Failed to play note", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "MIDI note and velocity are required", null)
        }
      }
      
      "stopNote" -> {
        val midiNote = call.argument<Int>("midiNote")
        if (midiNote != null) {
          try {
            nativeStopNote(midiNote)
            result.success(null)
          } catch (e: Exception) {
            result.error("SYNTH_ERROR", "Failed to stop note", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "MIDI note is required", null)
        }
      }
      
      "setOscillatorType" -> {
        val type = call.argument<String>("type")
        if (type != null) {
          try {
            nativeSetOscillatorType(type)
            result.success(null)
          } catch (e: Exception) {
            result.error("SYNTH_ERROR", "Failed to set oscillator type", e.message)
          }
        } else {
          result.error("INVALID_ARGS", "Oscillator type is required", null)
        }
      }
      
      // Audio Analysis
      "getSpectralData" -> {
        try {
          val spectralData = nativeGetSpectralData()
          result.success(spectralData.toList())
        } catch (e: Exception) {
          result.error("ANALYSIS_ERROR", "Failed to get spectral data", e.message)
        }
      }
      
      "getInputLevel" -> {
        try {
          val level = nativeGetInputLevel()
          result.success(level)
        } catch (e: Exception) {
          result.error("ANALYSIS_ERROR", "Failed to get input level", e.message)
        }
      }
      
      "getOutputLevel" -> {
        try {
          val level = nativeGetOutputLevel()
          result.success(level)
        } catch (e: Exception) {
          result.error("ANALYSIS_ERROR", "Failed to get output level", e.message)
        }
      }
      
      else -> {
        result.notImplemented()
      }
    }
  }

  private fun getAvailableAudioDevices(): List<String> {
    val devices = mutableListOf<String>()
    
    // Get audio devices from Android AudioManager
    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
      val audioDevices = audioManager.getDevices(AudioManager.GET_DEVICES_ALL)
      for (device in audioDevices) {
        devices.add(device.productName.toString())
      }
    } else {
      // Fallback for older Android versions
      devices.add("Default Audio Device")
    }
    
    return devices
  }
  
  private fun setAudioDevice(deviceName: String): Boolean {
    currentDevice = deviceName
    return true // Simplified implementation
  }
  
  private fun getMidiInputDevices(): List<String> {
    // TODO: Implement MIDI device discovery
    return listOf("MIDI Input 1", "MIDI Input 2")
  }
  
  private fun getMidiOutputDevices(): List<String> {
    // TODO: Implement MIDI device discovery
    return listOf("MIDI Output 1", "MIDI Output 2")
  }
  
  private fun openMidiInput(deviceName: String): Boolean {
    // TODO: Implement MIDI input opening
    return true
  }
  
  private fun openMidiOutput(deviceName: String): Boolean {
    // TODO: Implement MIDI output opening
    return true
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    if (isInitialized) {
      nativeShutdown()
    }
    channel.setMethodCallHandler(null)
  }
  
  // Native method declarations - these would be implemented in C++ using JNI
  private external fun nativeInitialize(): Boolean
  private external fun nativeShutdown()
  private external fun nativeSetSampleRate(sampleRate: Double)
  private external fun nativeSetBufferSize(bufferSize: Int)
  private external fun nativeStartAudioProcessing()
  private external fun nativeStopAudioProcessing()
  private external fun nativeSendMidiMessage(message: IntArray)
  private external fun nativeLoadAudioFile(filePath: String): Boolean
  private external fun nativeSaveAudioFile(filePath: String, format: String): Boolean
  private external fun nativeAddReverbEffect(parameters: Map<String, Any>)
  private external fun nativeAddDelayEffect(parameters: Map<String, Any>)
  private external fun nativeAddDistortionEffect(parameters: Map<String, Any>)
  private external fun nativeRemoveEffect(effectId: String)
  private external fun nativePlayNote(midiNote: Int, velocity: Double)
  private external fun nativeStopNote(midiNote: Int)
  private external fun nativeSetOscillatorType(type: String)
  private external fun nativeGetSpectralData(): DoubleArray
  private external fun nativeGetInputLevel(): Double
  private external fun nativeGetOutputLevel(): Double
}
