# Calculatrice (Flutter)

Calculatrice simple : + − × ÷, %, ±, effacer, retour arrière. Aucune base de données.

## Sur un ordinateur avec Flutter
    flutter create --org com.monapp --platforms=android,ios --project-name calculatrice .
    flutter pub get
    flutter run

## Avec Codemagic (sans installer Flutter)
Déposer ce dossier sur GitHub, connecter le dépôt à Codemagic,
puis lancer le workflow "android-apk" : l'APK est généré à la fin.
