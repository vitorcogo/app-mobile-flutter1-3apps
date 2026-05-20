package com.example.flutter1

import android.content.ContentUris
import android.content.ContentValues
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val CHANNEL = "habits_channel"
        private val CONTENT_URI: Uri =
            Uri.parse("content://com.example.habitosnativo.provider/habits")

        private const val COLUMN_ID = "id"
        private const val COLUMN_NAME = "name"
        private const val COLUMN_TYPE = "type"
        private const val COLUMN_IS_ACTIVE = "is_active"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            try {
                when (call.method) {
                    "getHabitsByType" -> {
                        val type = call.argument<String>("type") ?: ""
                        result.success(getHabitsByType(type))
                    }

                    "getCounts" -> {
                        result.success(getCounts())
                    }

                    "insertHabit" -> {
                        val name = call.argument<String>("name") ?: ""
                        val type = call.argument<String>("type") ?: ""
                        val isActive = call.argument<Boolean>("isActive") ?: true

                        insertHabit(name, type, isActive)
                        result.success(null)
                    }

                    "updateHabitName" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val name = call.argument<String>("name") ?: ""

                        updateHabitName(id, name)
                        result.success(null)
                    }

                    "updateHabitStatus" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val isActive = call.argument<Boolean>("isActive") ?: false

                        updateHabitStatus(id, isActive)
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("ANDROID_ERROR", e.message, null)
            }
        }
    }

    private fun getHabitsByType(type: String): List<Map<String, Any>> {
        val habits = mutableListOf<Map<String, Any>>()

        val cursor = contentResolver.query(
            CONTENT_URI,
            arrayOf(COLUMN_ID, COLUMN_NAME, COLUMN_TYPE, COLUMN_IS_ACTIVE),
            "$COLUMN_TYPE = ?",
            arrayOf(type),
            "$COLUMN_ID ASC"
        )

        cursor?.use {
            while (it.moveToNext()) {
                val id = it.getInt(it.getColumnIndexOrThrow(COLUMN_ID))
                val name = it.getString(it.getColumnIndexOrThrow(COLUMN_NAME))
                val habitType = it.getString(it.getColumnIndexOrThrow(COLUMN_TYPE))
                val isActive = it.getInt(it.getColumnIndexOrThrow(COLUMN_IS_ACTIVE))

                habits.add(
                    mapOf(
                        "id" to id,
                        "name" to name,
                        "type" to habitType,
                        "is_active" to isActive
                    )
                )
            }
        }

        return habits
    }

    private fun getCounts(): Map<String, Int> {
        val goodTotal = countBySelection("$COLUMN_TYPE = ?", arrayOf("good"))
        val goodActive = countBySelection(
            "$COLUMN_TYPE = ? AND $COLUMN_IS_ACTIVE = 1",
            arrayOf("good")
        )

        val badTotal = countBySelection("$COLUMN_TYPE = ?", arrayOf("bad"))
        val badActive = countBySelection(
            "$COLUMN_TYPE = ? AND $COLUMN_IS_ACTIVE = 1",
            arrayOf("bad")
        )

        return mapOf(
            "goodTotal" to goodTotal,
            "goodActive" to goodActive,
            "badTotal" to badTotal,
            "badActive" to badActive
        )
    }

    private fun countBySelection(selection: String, selectionArgs: Array<String>): Int {
        val cursor = contentResolver.query(
            CONTENT_URI,
            arrayOf(COLUMN_ID),
            selection,
            selectionArgs,
            null
        )

        return cursor?.use { it.count } ?: 0
    }

    private fun insertHabit(name: String, type: String, isActive: Boolean) {
        val values = ContentValues().apply {
            put(COLUMN_NAME, name)
            put(COLUMN_TYPE, type)
            put(COLUMN_IS_ACTIVE, if (isActive) 1 else 0)
        }

        contentResolver.insert(CONTENT_URI, values)
    }

    private fun updateHabitName(id: Int, name: String) {
        val values = ContentValues().apply {
            put(COLUMN_NAME, name)
        }

        val itemUri = ContentUris.withAppendedId(CONTENT_URI, id.toLong())
        contentResolver.update(itemUri, values, null, null)
    }

    private fun updateHabitStatus(id: Int, isActive: Boolean) {
        val values = ContentValues().apply {
            put(COLUMN_IS_ACTIVE, if (isActive) 1 else 0)
        }

        val itemUri = ContentUris.withAppendedId(CONTENT_URI, id.toLong())
        contentResolver.update(itemUri, values, null, null)
    }
}
