package com.example.my_fish

import android.graphics.BitmapFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.pytorch.IValue
import org.pytorch.Module
import org.pytorch.torchvision.TensorImageUtils
import java.io.File
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.IOException

class MainActivity : FlutterActivity() {
    private val channel = "com.joy.my_fish/pytorch"
    private var module: Module? = null
    private var classNames: List<String> = emptyList()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        loadModel()
        loadLabels()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            if (call.method == "predict") {
                if (module == null || classNames.isEmpty()) {
                    result.error("UNAVAILABLE", "Model or labels not loaded.", "Module or class names list is empty. Check Android Logcat for PYTORCH LOAD ERROR.")
                    return@setMethodCallHandler
                }
                
                try {
                    val imagePath = call.argument<String>("imagePath")
                    if (imagePath == null) {
                        result.error("INVALID_ARGUMENT", "imagePath is null", null)
                        return@setMethodCallHandler
                    }

                    // Run prediction on a background thread
                    Thread {
                        val predictionResult = runInference(imagePath)
                        // Post the result back to the main thread
                        runOnUiThread {
                            result.success(predictionResult)
                        }
                    }.start()

                } catch (e: Exception) {
                    runOnUiThread {
                        result.error("INFERENCE_ERROR", e.message, e.stackTraceToString())
                    }
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun runInference(imagePath: String): Map<String, Any> {
        val bitmap = BitmapFactory.decodeFile(imagePath)
        
        // Prepare image for model input
        val inputTensor = TensorImageUtils.bitmapToFloat32Tensor(
            bitmap,
            floatArrayOf(0.485f, 0.456f, 0.406f),
            floatArrayOf(0.229f, 0.224f, 0.225f)
        )

        // Run inference
        val outputTensor = module!!.forward(IValue.from(inputTensor)).toTensor()
        val scores = outputTensor.dataAsFloatArray

        val (maxIndex, maxConfidence) = softmax(scores)
        val predictedLabel = if (maxIndex in 0 until classNames.size) classNames[maxIndex] else "Unknown"

        return mapOf(
            "index" to maxIndex,
            "label" to predictedLabel,
            "confidence" to maxConfidence
        )
    }
    
    private fun softmax(scores: FloatArray): Pair<Int, Float> {
        var maxScore = -Float.MAX_VALUE
        var maxIndex = -1
        for (i in scores.indices) {
            if (scores[i] > maxScore) {
                maxScore = scores[i]
                maxIndex = i
            }
        }

        val expScores = scores.map { Math.exp(it.toDouble()) }
        val sumExpScores = expScores.sum()
        val confidence = (expScores[maxIndex] / sumExpScores).toFloat()

        return Pair(maxIndex, confidence)
    }

    private fun loadModel() {
        // Updated to use the short name 'model.ptl'
        try {
            module = Module.load(assetFilePath("model.ptl"))
            println("PYTORCH MODEL LOAD SUCCESS")
        } catch (e: Exception) {
            println("PYTORCH MODEL LOAD ERROR: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun loadLabels() {
        // Updated to use the short name 'labels.json'
        try {
            val jsonString = readAsset("labels.json")
            
            classNames = jsonString.trim()
                .removePrefix("[")
                .removeSuffix("]")
                .split("\",\"")
                .map { it.removePrefix("\"").removeSuffix("\"") }

            println("LABELS LOAD SUCCESS: ${classNames.size} classes loaded")
        } catch (e: Exception) {
            println("LABELS LOAD ERROR: ${e.message}")
            e.printStackTrace()
        }
    }

    @Throws(IOException::class)
    private fun readAsset(assetName: String): String {
        return assets.open(assetName).bufferedReader(Charsets.UTF_8).use { it.readText() }
    }

    @Throws(IOException::class)
    private fun assetFilePath(assetName: String): String {
        val file = File(filesDir, assetName)
        assets.open(assetName).use { inputStream ->
            FileOutputStream(file).use { outputStream ->
                val buffer = ByteArray(4 * 1024)
                var read: Int
                while (inputStream.read(buffer).also { read = it } != -1) {
                    outputStream.write(buffer, 0, read)
                }
                outputStream.flush()
            }
        }
        return file.absolutePath
    }
}
