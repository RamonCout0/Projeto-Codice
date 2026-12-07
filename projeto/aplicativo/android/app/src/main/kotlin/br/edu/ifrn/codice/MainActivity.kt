package br.edu.ifrn.codice

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val presenca by lazy { PresencaBle(this) }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val canais = engine.dartExecutor.binaryMessenger
        EventChannel(canais, "codice/presenca/eventos").setStreamHandler(presenca)
        MethodChannel(canais, "codice/presenca").setMethodCallHandler { chamada, resultado ->
            if (chamada.method == "pedirPermissao") presenca.pedirPermissao(resultado)
            else resultado.notImplemented()
        }
    }

    override fun onRequestPermissionsResult(codigo: Int, nomes: Array<out String>, resultados: IntArray) {
        super.onRequestPermissionsResult(codigo, nomes, resultados)
        if (codigo == 7413) presenca.recebeuPermissao()
    }

    override fun onStop() {
        presenca.parar()
        super.onStop()
    }
}
