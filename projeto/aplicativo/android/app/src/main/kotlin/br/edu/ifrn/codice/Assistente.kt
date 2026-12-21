package br.edu.ifrn.codice

import android.app.Activity
import android.net.Uri
import android.os.BatteryManager
import android.content.Intent
import android.provider.AlarmClock
import android.provider.CalendarContract
import android.provider.ContactsContract
import android.provider.MediaStore
import android.provider.Settings
import android.speech.RecognizerIntent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// O Android exibe a interface de cada ação. O app não grava áudio em segundo plano.
class Assistente(private val tela: Activity) : MethodChannel.MethodCallHandler {
    private var entradaPendente: MethodChannel.Result? = null
    private val pedido = 7421

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val texto = call.argument<String>("texto").orEmpty()
        try {
            val acao = when (call.method) {
                "ditar" -> {
                    if (entradaPendente != null) return result.error("ocupado", "Ditado em curso", null)
                    val ouvir = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                        .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                        .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "pt-BR")
                        .putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
                    tela.startActivityForResult(ouvir, pedido)
                    entradaPendente = result
                    return
                }
                "permissoes" -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + tela.packageName))
                "camera" -> Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA)
                "som" -> Intent(Settings.ACTION_SOUND_SETTINGS)
                "contato" -> {
                    if (entradaPendente != null) return result.error("ocupado", "Ação em curso", null)
                    tela.startActivityForResult(Intent(Intent.ACTION_PICK, ContactsContract.CommonDataKinds.Phone.CONTENT_URI), pedido + 1)
                    entradaPendente = result
                    return
                }
                "navegar" -> {
                    val pagina = Uri.parse(texto)
                    if (pagina.scheme != "https" || pagina.host.isNullOrEmpty() || pagina.userInfo != null)
                        return result.error("url", "Informe um link HTTPS.", null)
                    Intent(Intent.ACTION_VIEW, pagina).addCategory(Intent.CATEGORY_BROWSABLE)
                }
                "bateria" -> {
                    val carga = tela.getSystemService(BatteryManager::class.java)
                        .getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                    result.success(if (carga in 0..100) "Bateria em $carga%" else "Carga indisponível")
                    return
                }
                "rota" -> Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=" + Uri.encode(texto)))
                "ligar" -> Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", texto, null))
                "sms" -> Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:")).putExtra("sms_body", texto)
                "email" -> Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:")).putExtra(Intent.EXTRA_TEXT, texto)
                "timer" -> {
                    val minutos = texto.toIntOrNull()
                    if (minutos == null || minutos !in 1..1440)
                        return result.error("tempo", "Escolha entre 1 e 1440 minutos.", null)
                    Intent(AlarmClock.ACTION_SET_TIMER)
                        .putExtra(AlarmClock.EXTRA_LENGTH, minutos * 60)
                        .putExtra(AlarmClock.EXTRA_SKIP_UI, false)
                }
                "agenda" -> Intent(Intent.ACTION_INSERT, CalendarContract.Events.CONTENT_URI)
                    .putExtra(CalendarContract.Events.TITLE, texto)
                    .apply {
                        call.argument<Number>("inicio")?.toLong()?.let {
                            putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, it)
                            putExtra(CalendarContract.EXTRA_EVENT_END_TIME, it + 3600000L)
                        }
                    }
                "alarme" -> Intent(AlarmClock.ACTION_SET_ALARM)
                    .putExtra(AlarmClock.EXTRA_MESSAGE, texto)
                    .apply {
                        val hora = call.argument<Int>("hora")
                        val minuto = call.argument<Int>("minuto")
                        if (hora != null && minuto != null && hora in 0..23 && minuto in 0..59) {
                            putExtra(AlarmClock.EXTRA_HOUR, hora)
                            putExtra(AlarmClock.EXTRA_MINUTES, minuto)
                        }
                    }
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
        if (codigo == pedido + 1) {
            val uri = dados?.data
            val numero = if (status == Activity.RESULT_OK && uri?.authority == ContactsContract.AUTHORITY) {
                runCatching {
                    val campo = ContactsContract.CommonDataKinds.Phone.NUMBER
                    tela.contentResolver.query(uri, arrayOf(campo), null, null, null)?.use {
                        if (it.moveToFirst()) it.getString(0) else null
                    }
                }.getOrNull()
            } else null
            entradaPendente?.success(numero)
            entradaPendente = null
            return true
        }
        if (codigo != pedido) return false
        val texto = if (status == Activity.RESULT_OK)
            dados?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() else null
        entradaPendente?.success(texto)
        entradaPendente = null
        return true
    }

    fun cancelar() { entradaPendente?.success(null); entradaPendente = null }
}
