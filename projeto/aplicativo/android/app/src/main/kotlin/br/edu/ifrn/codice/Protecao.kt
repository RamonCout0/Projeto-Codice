package br.edu.ifrn.codice

import android.app.Activity
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.view.WindowManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class Protecao(private val tela: Activity) : MethodChannel.MethodCallHandler {
    private val prefs = tela.getSharedPreferences("protecao", Activity.MODE_PRIVATE)
    private var sinal: CancellationSignal? = null
    private val ativa get() = prefs.getBoolean("ativa", false)

    fun protegerJanela() {
        if (ativa) tela.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        else tela.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    fun cancelar() { sinal?.cancel() }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "estado") {
            protegerJanela()
            result.success(mapOf("ativa" to ativa, "suportado" to (Build.VERSION.SDK_INT >= 30)))
            return
        }
        if (call.method !in listOf("abrir", "ativar", "desativar")) return result.notImplemented()
        if (Build.VERSION.SDK_INT < 30 || sinal != null) return result.success(false)
        val opcoes = BiometricManager.Authenticators.BIOMETRIC_STRONG or
            BiometricManager.Authenticators.DEVICE_CREDENTIAL
        if (tela.getSystemService(BiometricManager::class.java).canAuthenticate(opcoes) != BiometricManager.BIOMETRIC_SUCCESS) {
            return result.error("bloqueio", "Configure um bloqueio de tela no Android.", null)
        }
        val atual = CancellationSignal()
        sinal = atual
        try {
            BiometricPrompt.Builder(tela)
                .setTitle(when(call.method) {
                    "ativar" -> "Proteger o Códice"
                    "desativar" -> "Desativar proteção do Códice"
                    else -> "Desbloquear o Códice"
                })
                .setAllowedAuthenticators(opcoes)
                .build().authenticate(atual, tela.mainExecutor, object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(r: BiometricPrompt.AuthenticationResult) {
                        if (sinal !== atual) return
                        sinal = null
                        if (atual.isCanceled) return result.success(false)
                        val ok = call.method == "abrir" || prefs.edit().putBoolean("ativa", call.method == "ativar").commit()
                        protegerJanela()
                        result.success(ok)
                    }
                    override fun onAuthenticationError(code: Int, msg: CharSequence) {
                        if (sinal !== atual) return
                        sinal = null
                        result.success(false)
                    }
                })
        } catch (_: RuntimeException) {
            sinal = null
            result.error("bloqueio", "Autenticação indisponível.", null)
        }
    }
}
