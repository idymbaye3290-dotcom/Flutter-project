import 'package:flutter/material.dart';

void main() => runApp(const TaxiApp());

const vert = Color(0xFF0F766E);

void ouvrir(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class TaxiApp extends StatelessWidget {
  const TaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mon Taxi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: vert)),
      home: const Bienvenue(),
    );
  }
}

/// Page simple : un titre et une liste d'elements.
class Ecran extends StatelessWidget {
  const Ecran(this.titre, this.enfants, {super.key});
  final String titre;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: ListView(padding: const EdgeInsets.all(20), children: enfants),
    );
  }
}

class Bouton extends StatelessWidget {
  const Bouton(this.texte, this.action, {super.key});
  final String texte;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        onPressed: action,
        child: Text(texte),
      ),
    );
  }
}

class Ligne extends StatelessWidget {
  const Ligne(this.icone, this.titre, this.detail, this.action, {super.key});
  final IconData icone;
  final String titre;
  final String detail;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone, color: vert),
        title: Text(titre),
        subtitle: Text(detail),
        trailing: const Icon(Icons.chevron_right),
        onTap: action,
      ),
    );
  }
}

/// Carte factice (pas de vraie carte dans le prototype).
class FausseCarte extends StatelessWidget {
  const FausseCarte({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: const Color(0xFFDBE8E4), borderRadius: BorderRadius.circular(20)),
      child: const Center(child: Icon(Icons.local_taxi, size: 72, color: vert)),
    );
  }
}

void info(BuildContext context, String texte) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$texte (démonstration)')));
}

class Bienvenue extends StatelessWidget {
  const Bienvenue({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Bienvenue', [
      const FausseCarte(),
      Text('Votre course, au prix annoncé.', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 24),
      Bouton('Commencer', () => ouvrir(context, const Connexion())),
    ]);
  }
}

class Connexion extends StatelessWidget {
  const Connexion({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Connexion', [
      const TextField(keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'Numéro de téléphone', border: OutlineInputBorder())),
      const SizedBox(height: 16),
      Bouton('Continuer', () {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Principal()), (_) => false);
      }),
    ]);
  }
}

class Principal extends StatefulWidget {
  const Principal({super.key});

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [Accueil(), Trajets(), Portefeuille(), Profil()];
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.route), label: 'Trajets'),
          NavigationDestination(icon: Icon(Icons.wallet), label: 'Portefeuille'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class Accueil extends StatelessWidget {
  const Accueil({super.key});

  @override
  Widget build(BuildContext context) {
    void choisir() => ouvrir(context, const Choix());
    return Ecran('Où allons-nous ?', [
      const FausseCarte(),
      Bouton('Choisir une destination', choisir),
      Ligne(Icons.home, 'Maison', 'Lieu enregistré', choisir),
      Ligne(Icons.work, 'Travail', 'Tevragh Zeina', choisir),
      Ligne(Icons.flight, 'Aéroport', 'Oumtounsy', choisir),
      Ligne(Icons.inventory_2, 'Envoyer un colis', 'Livraison en ville', () => ouvrir(context, const Colis())),
    ]);
  }
}

class Choix extends StatelessWidget {
  const Choix({super.key});

  @override
  Widget build(BuildContext context) {
    Widget offre(String nom, String prix) =>
        Ligne(Icons.directions_car, nom, prix, () => ouvrir(context, Confirmation(nom, prix)));
    return Ecran('Choisissez votre course', [
      const FausseCarte(),
      offre('Économique', '150 MRU'),
      offre('Confort', '220 MRU'),
      offre('4x4 famille', '350 MRU'),
    ]);
  }
}

class Confirmation extends StatelessWidget {
  const Confirmation(this.nom, this.prix, {super.key});
  final String nom;
  final String prix;

  @override
  Widget build(BuildContext context) {
    return Ecran('Confirmation', [
      Ligne(Icons.directions_car, nom, prix, () => info(context, nom)),
      Ligne(Icons.payments, 'Paiement', 'Espèces', () => info(context, 'Paiement')),
      Bouton('Confirmer la course', () => ouvrir(context, const Suivi())),
    ]);
  }
}

class Suivi extends StatelessWidget {
  const Suivi({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Arrivée dans 3 min', [
      const FausseCarte(),
      Ligne(Icons.person, 'Chauffeur exemple', 'Appeler', () => info(context, 'Appel')),
      Ligne(Icons.pin, 'Code de départ', '4827', () => info(context, 'Code 4827')),
      Ligne(Icons.share, 'Partager mon trajet', 'Avec un proche', () => info(context, 'Partage')),
      Bouton('SOS', () => info(context, 'SOS : aucune alerte envoyée')),
      Bouton('Terminer la course', () => Navigator.popUntil(context, (r) => r.isFirst)),
    ]);
  }
}

class Colis extends StatelessWidget {
  const Colis({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Envoyer un colis', [
      const TextField(decoration: InputDecoration(labelText: 'Destinataire', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      const TextField(decoration: InputDecoration(labelText: 'Adresse ou repère', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      Bouton('Valider', () => ouvrir(context, const SuiviColis())),
    ]);
  }
}

class SuiviColis extends StatelessWidget {
  const SuiviColis({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Suivi du colis', [
      const FausseCarte(),
      const ListTile(leading: Icon(Icons.check_circle, color: vert), title: Text('Colis créé')),
      const ListTile(leading: Icon(Icons.local_shipping, color: vert), title: Text('En route')),
      const ListTile(leading: Icon(Icons.circle_outlined), title: Text('Livré')),
      Bouton("Retour à l'accueil", () => Navigator.popUntil(context, (r) => r.isFirst)),
    ]);
  }
}

class Trajets extends StatelessWidget {
  const Trajets({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Mes trajets', [
      Ligne(Icons.schedule, 'Demain 07:30', 'Maison vers Aéroport', () => ouvrir(context, const Suivi())),
      Ligne(Icons.history, 'Hier', 'Travail, 220 MRU', () => ouvrir(context, const Choix())),
    ]);
  }
}

class Portefeuille extends StatelessWidget {
  const Portefeuille({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Portefeuille', [
      Text('0 MRU', style: Theme.of(context).textTheme.displaySmall),
      Bouton('Recharger', () => info(context, 'Recharge')),
    ]);
  }
}

class Profil extends StatelessWidget {
  const Profil({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecran('Profil', [
      Ligne(Icons.language, 'Langue', 'Français', () => info(context, 'Langue')),
      Ligne(Icons.help, 'Aide', 'Nous contacter', () => info(context, 'Aide')),
      Bouton('Se déconnecter', () {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Bienvenue()), (_) => false);
      }),
    ]);
  }
}
