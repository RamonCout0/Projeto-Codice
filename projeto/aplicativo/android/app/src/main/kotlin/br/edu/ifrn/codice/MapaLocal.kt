package br.edu.ifrn.codice

import android.Manifest.permission.ACCESS_FINE_LOCATION
import android.app.Activity
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.location.*
import android.os.*
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Uma solicitação por toque. Nenhuma posição é enviada ao servidor.
class MapaLocal(private val tela: Activity) : MethodChannel.MethodCallHandler, LocationListener {
    private val gps = tela.getSystemService(LocationManager::class.java)
    private val fila = Handler(Looper.getMainLooper())
    private var resposta: MethodChannel.Result? = null
    private val limite = Runnable { cancelar() }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "cancelar") { cancelar(); result.success(null); return }
        if (call.method != "posicao") return result.notImplemented()
        if (resposta != null) return result.error("ocupado", "Busca em andamento.", null)
        resposta = result
        if (tela.checkSelfPermission(ACCESS_FINE_LOCATION) == PERMISSION_GRANTED) permissaoRespondida()
        else tela.requestPermissions(arrayOf(android.Manifest.permission.ACCESS_COARSE_LOCATION, ACCESS_FINE_LOCATION), 7415)
    }

    fun permissaoRespondida() {
        if (resposta == null) return
        if (tela.checkSelfPermission(ACCESS_FINE_LOCATION) != PERMISSION_GRANTED)
            return falha("Permita localização precisa para descobrir lugares.")
        try {
            if (!gps.isProviderEnabled(LocationManager.GPS_PROVIDER)) return falha("Ative o GPS.")
            gps.requestLocationUpdates(LocationManager.GPS_PROVIDER, 1000L, 0f, this)
            fila.postDelayed(limite, 30000)
        } catch (_: RuntimeException) { cancelar() }
    }

    private fun concluir(): MethodChannel.Result? {
        fila.removeCallbacks(limite)
        runCatching { gps.removeUpdates(this) }
        return resposta.also { resposta = null }
    }
    private fun falha(msg: String) { concluir()?.error("gps", msg, null) }
    fun cancelar() = falha("Sem posição precisa. Tente novamente ao ar livre.")
    override fun onLocationChanged(p: Location) {
        if (p.hasAccuracy() && p.accuracy <= 40 &&
            SystemClock.elapsedRealtimeNanos() - p.elapsedRealtimeNanos in 0L..10000000000L)
            concluir()?.success(listOf(p.latitude, p.longitude))
    }
    override fun onProviderDisabled(provider: String) = cancelar()
    override fun onProviderEnabled(provider: String) {}
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
}
