import 'package:epopeja_karta/models/rulebook.dart';

/// Rule book: name and question of each Postawa, in English.
const Map<PostawaId, (String, String)> kPostawyEn =
    <PostawaId, (String, String)>{
      PostawaId.nieszczesliwieZakochany: (
        'Unhappily in love',
        'how much is he ready to sacrifice for love?',
      ),
      PostawaId.spragnionyCzynu: (
        'Hungry for deeds',
        'what does he seek in great deeds?',
      ),
      PostawaId.ufnyOpatrznosci: (
        'Trusting in Providence',
        'how far will he carry his trust?',
      ),
      PostawaId.zdystansowanyTworca: (
        'Detached creator',
        'why does he flee from his own work?',
      ),
      PostawaId.odkrywcaNieznanego: (
        'Explorer of the unknown',
        'why does the world interest him?',
      ),
      PostawaId.zbiegZPrzeszlosci: (
        'Fugitive from the past',
        'what forced him to flee?',
      ),
      PostawaId.odkrywcaTradycji: (
        'Discoverer of tradition',
        'why does he value a bond with history?',
      ),
      PostawaId.ezoteryk: (
        'Esotericist',
        'what secrets does he seek in the other world?',
      ),
      PostawaId.badaczNatury: (
        'Student of nature',
        'what disquiet does he hide out among the wilds?',
      ),
      PostawaId.dandys: (
        'Dandy',
        'what does he hide behind a beautiful surface?',
      ),
      PostawaId.medium: ('Medium', 'why do the spirits reach out to him?'),
      PostawaId.zatrwozonyObserwator: (
        'Fearful observer',
        'what in the world terrifies him?',
      ),
    };
