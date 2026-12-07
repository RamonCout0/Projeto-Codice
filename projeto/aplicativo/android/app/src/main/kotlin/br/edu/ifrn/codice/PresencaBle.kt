package br.edu.ifrn.codice

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothManager
import android.bluetooth.le.*
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.ParcelUuid
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.security.SecureRandom

/** O anúncio contém somente o serviço Códice e um código novo a cada sessão. */
class PresencaBle(private val activity: Activity) : EventChannel.StreamHandler {
    private val servico = ParcelUuid.fromString("8562e8f0-f6e6-47de-a388-ea306559b9d2")
    private val manager = activity.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
    private var eventos: EventChannel.EventSink? = null
    private var respostaPermissao: MethodChannel.Result? = null
    private var scanner: BluetoothLeScanner? = null
    private var emissor: BluetoothLeAdvertiser? = null
    private var anuncio: AdvertiseCallback? = null
    private var busca: ScanCallback? = null
    private fun permissoes() = if (Build.VERSION.SDK_INT >= 31) arrayOf(
        Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT,
        Manifest.permission.BLUETOOTH_ADVERTISE
    ) else arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)

    fun pedirPermissao(resultado: MethodChannel.Result) {
        if (permissoes().all { activity.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }) {
            resultado.success(true)
        } else if (respostaPermissao == null) {
            respostaPermissao = resultado
            activity.requestPermissions(permissoes(), 7413)
        } else {
            resultado.error("ocupado", "Já existe um pedido de permissão aberto.", null)
        }
    }

    fun recebeuPermissao() {
        respostaPermissao?.success(permissoes().all {
            activity.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED
        })
        respostaPermissao = null
    }

    @SuppressLint("MissingPermission")
    override fun onListen(argumentos: Any?, sink: EventChannel.EventSink) {
        parar()
        eventos = sink
        try {
            val adapter = manager?.adapter
            if (adapter == null || !adapter.isEnabled) {
                falhar("Ative o Bluetooth para iniciar a busca.")
                return
            }
            val leitor = adapter.bluetoothLeScanner
            val transmissor = adapter.bluetoothLeAdvertiser
            if (leitor == null || transmissor == null || !adapter.isMultipleAdvertisementSupported) {
                falhar("Este aparelho precisa oferecer busca e anúncio Bluetooth LE.")
                return
            }
            val codigo = ByteArray(4).also { SecureRandom().nextBytes(it) }
            fun exibir(bytes: ByteArray) = bytes.joinToString("") { "%02X".format(it.toInt() and 255) }
            val callbackBusca = object : ScanCallback() {
                override fun onScanResult(tipo: Int, r: ScanResult) {
                    val outro = r.scanRecord?.getServiceData(servico) ?: return
                    if (outro.size == 4 && !outro.contentEquals(codigo) && eventos === sink)
                        sink.success(mapOf("encontrado" to exibir(outro)))
                }
                override fun onScanFailed(erro: Int) {
                    if (eventos === sink) falhar("A busca foi interrompida pelo Android (código $erro).")
                }
            }
            val callbackAnuncio = object : AdvertiseCallback() {
                override fun onStartSuccess(settings: AdvertiseSettings) {
                    if (eventos === sink) sink.success(mapOf("meuCodigo" to exibir(codigo)))
                }
                override fun onStartFailure(erro: Int) {
                    if (eventos === sink) falhar("Não foi possível anunciar a presença (código $erro).")
                }
            }
            scanner = leitor; emissor = transmissor; anuncio = callbackAnuncio; busca = callbackBusca
            val filtro = ScanFilter.Builder().setServiceUuid(servico).build()
            leitor.startScan(listOf(filtro), ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build(), callbackBusca)
            val config = AdvertiseSettings.Builder().setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
                .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_MEDIUM).setConnectable(true).build()
            val pacote = AdvertiseData.Builder().addServiceUuid(servico).build()
            val resposta = AdvertiseData.Builder().addServiceData(servico, codigo).build()
            transmissor.startAdvertising(config, pacote, resposta, callbackAnuncio)
        } catch (e: SecurityException) {
            falhar("Autorize dispositivos próximos para usar a presença.")
        } catch (e: IllegalStateException) {
            falhar("O Bluetooth foi desligado durante a busca.")
        }
    }

    private fun falhar(mensagem: String) {
        eventos?.error("presenca", mensagem, null)
        parar()
    }

    @SuppressLint("MissingPermission")
    fun parar() {
        val atual = eventos
        eventos = null
        runCatching { busca?.let { scanner?.stopScan(it) } }
        runCatching { anuncio?.let { emissor?.stopAdvertising(it) } }
        scanner = null; emissor = null; busca = null; anuncio = null
        atual?.endOfStream()
    }

    override fun onCancel(argumentos: Any?) = parar()
}
