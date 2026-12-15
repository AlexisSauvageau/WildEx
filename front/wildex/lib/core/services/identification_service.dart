import '../models/species.dart';

// =====================================================================
//  SERVICE D'IDENTIFICATION PAR IA
//
//  ⚠️ Ce fichier est un SQUELETTE : l'IA n'est pas branchée.
//  Il sera complété par un autre développeur. Le reste de l'appli
//  utilise déjà ce "contrat" (les classes et la fonction `identify`
//  ci-dessous) : tant que le contrat ne change pas, rien d'autre
//  n'a besoin d'être modifié.
// =====================================================================

/// Résultat renvoyé par l'IA quand on lui envoie une photo.
class IdentificationResult {
  const IdentificationResult({
    required this.species,
    required this.confidence,
    required this.alreadyInCollection,
    required this.observationsCount,
  });

  final Species species;
  final double confidence; // de 0.0 à 1.0 (0.74 = 74 %)
  final bool alreadyInCollection;
  final int observationsCount; // combien de fois l'utilisateur l'a déjà vue
}

/// À lever quand il n'y a pas d'internet -> l'appli affiche "You're offline".
class OfflineException implements Exception {}

/// À lever quand l'IA échoue -> l'appli affiche "We couldn't identify the animal".
class IdentificationFailedException implements Exception {}

class IdentificationService {
  IdentificationService._();

  /// En dessous de ce seuil de confiance, l'appli affiche
  /// "Uncertain identification" (voir processing_screen.dart).
  static const double minConfidence = 0.80;

  /// Envoie la photo à l'IA et renvoie l'espèce identifiée.
  ///
  /// Contrat à respecter :
  ///  - renvoie un [IdentificationResult] si l'IA a reconnu quelque chose ;
  ///  - renvoie `null` si rien n'a été reconnu (c'est le cas tant que
  ///    l'IA n'est pas branchée) ;
  ///  - lève [OfflineException] s'il n'y a pas de réseau ;
  ///  - lève [IdentificationFailedException] (ou toute autre exception)
  ///    en cas d'erreur.
  ///
  /// Dans tous les cas l'appli sait quoi afficher : rien ne plante.
  static Future<IdentificationResult?> identify(String imagePath) async {
    // TODO(ia): implémenter l'identification, par exemple :
    //   - POST /api/identifications  (multipart/form-data, champ "photo")
    //   - réponse JSON : { species: {...}, confidence: 0.96,
    //                      alreadyInCollection: false, observationsCount: 1 }
    //   - gérer : pas de réseau, erreur 4xx/5xx, timeout.

    // En attendant : l'IA "ne fait rien" => aucun résultat.
    return null;
  }
}