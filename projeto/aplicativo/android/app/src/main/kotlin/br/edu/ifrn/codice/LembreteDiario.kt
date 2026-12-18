package br.edu.ifrn.codice

import android.Manifest
import android.app.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import java.util.Calendar

/** Agenda a próxima ocorrência no horário local, inclusive após mudança de fuso. */
class LembreteDiario : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val minutos = horario(context)
        if (minutos < 0) return
        if (intent.action == DISPARAR && permitido(context)) {
            val manager = context.getSystemService(NotificationManager::class.java)
            val abrir = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (abrir != null) {
                val destino = PendingIntent.getActivity(context, 0, abrir, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
                val construtor = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CANAL)
                    else @Suppress("DEPRECATION") Notification.Builder(context)
                // Nenhuma lembrança pessoal aparece na tela bloqueada.
                val perguntas = listOf(
                    "O que você gostaria de lembrar sobre hoje?",
                    "Qual foi a pequena vitória do seu dia?",
                    "Alguém te ensinou algo novo hoje?",
                    "O que você quer experimentar amanhã?",
                    "Qual foi a melhor conversa do seu dia?",
                    "Teve algo que fez você sorrir?",
                    "O que você aprendeu sobre si hoje?"
                )
                val pergunta = perguntas[Calendar.getInstance().get(Calendar.DAY_OF_YEAR) % perguntas.size]
                manager.notify(193, construtor.setSmallIcon(android.R.drawable.ic_menu_edit)
                    .setContentTitle("Diário do Códice").setContentText(pergunta)
                    .setContentIntent(destino).setAutoCancel(true).build())
            }
        }
        agendar(context, minutos)
    }

    companion object {
        private const val DISPARAR = "br.edu.ifrn.codice.LEMBRETE"
        private const val CANAL = "diario"
        private fun prefs(c: Context) = c.getSharedPreferences("diario.lembrete", Context.MODE_PRIVATE)
        fun horario(c: Context) = prefs(c).getInt("minutos", -1)
        fun permitido(c: Context): Boolean {
            val manager = c.getSystemService(NotificationManager::class.java)
            if (Build.VERSION.SDK_INT >= 26) manager.createNotificationChannel(NotificationChannel(CANAL, "Lembretes do diário", NotificationManager.IMPORTANCE_DEFAULT))
            return (Build.VERSION.SDK_INT < 33 || c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED)
                && (Build.VERSION.SDK_INT < 24 || manager.areNotificationsEnabled())
                && (Build.VERSION.SDK_INT < 26 || manager.getNotificationChannel(CANAL).importance != NotificationManager.IMPORTANCE_NONE)
        }

        fun configurar(c: Context, minutos: Int) {
            require(minutos in -1..1439)
            prefs(c).edit().putInt("minutos", minutos).apply()
            agendar(c, minutos)
        }

        private fun agendar(c: Context, minutos: Int) {
            val alarme = c.getSystemService(AlarmManager::class.java)
            val destino = PendingIntent.getBroadcast(c, 193, Intent(c, LembreteDiario::class.java).setAction(DISPARAR),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            alarme.cancel(destino)
            if (minutos < 0) return
            val alvo = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, minutos / 60); set(Calendar.MINUTE, minutos % 60)
                set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
            }
            alarme.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, alvo.timeInMillis, destino)
        }
    }
}
