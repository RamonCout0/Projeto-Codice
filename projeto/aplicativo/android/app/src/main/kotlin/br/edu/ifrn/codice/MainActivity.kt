package br.edu.ifrn.codice

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onDestroy() { protecao.cancelar(); assistente.cancelar(); mapa.cancelar(); super.onDestroy() }
    private val assistente by lazy { Assistente(this) }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: android.content.Intent?) {
        if (!assistente.receber(requestCode, resultCode, data)) super.onActivityResult(requestCode, resultCode, data)
    }
    private val protecao by lazy { Protecao(this) }
    private val mapa by lazy { MapaLocal(this) }
    private val presenca by lazy { PresencaBle(this) }

    private var respostaLembrete: MethodChannel.Result? = null
    private var minutosLembrete = -1

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val canais = engine.dartExecutor.binaryMessenger
        protecao.protegerJanela()
        MethodChannel(canais, "codice/protecao").setMethodCallHandler(protecao)
        MethodChannel(canais, "codice/assistente").setMethodCallHandler(assistente)
        MethodChannel(canais, "codice/mapa").setMethodCallHandler(mapa)
        MethodChannel(canais, "codice/lembrete").setMethodCallHandler { chamada, resultado ->
            when (chamada.method) {
                "horario" -> resultado.success(LembreteDiario.horario(this))
                "configurar" -> {
                    val minutos = chamada.arguments as? Int
                    if (minutos == null || minutos !in -1..1439) {
                        resultado.error("horario", "Horário inválido.", null)
                    } else if (minutos == -1 || LembreteDiario.permitido(this)) {
                        LembreteDiario.configurar(this, minutos)
                        resultado.success(true)
                    } else if (android.os.Build.VERSION.SDK_INT >= 33 && respostaLembrete == null) {
                        respostaLembrete = resultado
                        minutosLembrete = minutos
                        requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 7414)
                    } else resultado.success(false)
                }
                else -> resultado.notImplemented()
            }
        }
        EventChannel(canais, "codice/presenca/eventos").setStreamHandler(presenca)
        MethodChannel(canais, "codice/presenca").setMethodCallHandler { chamada, resultado ->
            if (chamada.method == "pedirPermissao") presenca.pedirPermissao(resultado)
            else resultado.notImplemented()
        }
    }

    override fun onRequestPermissionsResult(codigo: Int, nomes: Array<out String>, resultados: IntArray) {
        super.onRequestPermissionsResult(codigo, nomes, resultados)
        if (codigo == 7415) mapa.permissaoRespondida()
        if (codigo == 7413) presenca.recebeuPermissao()
        if (codigo == 7414) {
            val permitido = LembreteDiario.permitido(this)
            if (permitido) LembreteDiario.configurar(this, minutosLembrete)
            respostaLembrete?.success(permitido)
            respostaLembrete = null
        }
    }

    override fun onStop() {
        presenca.parar()
        super.onStop()
    }
}
