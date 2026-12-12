# R8 borra el constructor que Room busca por reflexión (WorkManager, que trae AdMob)
# y la app de release se cierra al abrir.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
