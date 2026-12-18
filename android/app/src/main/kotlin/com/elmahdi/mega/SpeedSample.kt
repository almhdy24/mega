package com.elmahdi.mega

data class SpeedSample(val rx: Long, val tx: Long, val elapsedMs: Long) {
    fun rateSince(previous: SpeedSample?): Pair<Long, Long>? {
        if (previous == null || previous.rx < 0 || previous.tx < 0 ||
            rx < previous.rx || tx < previous.tx || elapsedMs <= previous.elapsedMs) return null
        val seconds = (elapsedMs - previous.elapsedMs) / 1000.0
        return Pair(((rx - previous.rx) / seconds).toLong(), ((tx - previous.tx) / seconds).toLong())
    }
}
