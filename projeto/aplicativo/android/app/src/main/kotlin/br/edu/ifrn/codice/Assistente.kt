package br.edu.ifrn.codice

import android.app.Activity
import android.content.Intent
import android.provider.AlarmClock
import android.provider.CalendarContract
import android.speech.RecognizerIntent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// O Android exibe a interface de cada ação. O app não grava áudio em segundo plano.
class Assistente(private val tela: Activity) : MethodChannel.MethodCallHandler {
    private var ditado: MethodChannel.Result? = null
    private val pedido = 7421

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val texto = call.argument<String>("texto").orEmpty()
        try {
            val acao = when (call.method) {
                "ditar" -> {
                    if (ditado != null) return result.error("ocupado", "Ditado em curso", null)
                    val ouvir = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                        .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                        .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "pt-BR")
                        .putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
                    tela.startActivityForResult(ouvir, pedido)
                    ditado = result
                    return
                }
                "agenda" -> Intent(Intent.ACTION_INSERT, CalendarContract.Events.CONTENT_URI)
                    .putExtra(CalendarContract.Events.TITLE, texto)
                "alarme" -> Intent(AlarmClock.ACTION_SET_ALARM)
                    .putExtra(AlarmClock.EXTRA_MESSAGE, texto)
                    .putExtra(AlarmClock.EXTRA_SKIP_UI, false)
                "nota" -> Intent.createChooser(Intent(Intent.ACTION_SEND)
                    .setType("text/plain").putExtra(Intent.EXTRA_TEXT, texto), "Salvar ou compartilhar")
                else -> return result.notImplemented()
            }
            tela.startActivity(acao)
            result.success(null)
        } catch (_: RuntimeException) {
            result.error("indisponivel", "Não encontrei um aplicativo compatível.", null)
        }
    }

    fun receber(codigo: Int, status: Int, dados: Intent?): Boolean {
        if (codigo != pedido) return false
        val texto = if (status == Activity.RESULT_OK)
            dados?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() else null
        ditado?.success(texto)
        ditado = null
        return true
    }

    fun cancelar() { ditado?.success(null); ditado = null }
}
