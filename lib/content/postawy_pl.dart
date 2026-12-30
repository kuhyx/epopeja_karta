import 'package:epopeja_karta/models/rulebook.dart';

/// Rule book: name and question of each Postawa, in Polish.
const Map<PostawaId, (String, String)> kPostawyPl =
    <PostawaId, (String, String)>{
      PostawaId.nieszczesliwieZakochany: (
        'Nieszczęśliwie zakochany',
        'ile jest gotów poświęcić dla miłości?',
      ),
      PostawaId.spragnionyCzynu: (
        'Spragniony czynu',
        'czego szuka w wielkich dziełach?',
      ),
      PostawaId.ufnyOpatrznosci: (
        'Ufny Opatrzności',
        'jak daleko posunie się w swoim zaufaniu?',
      ),
      PostawaId.zdystansowanyTworca: (
        'Zdystansowany twórca',
        'czemu ucieka od swego dzieła?',
      ),
      PostawaId.odkrywcaNieznanego: (
        'Odkrywca nieznanego',
        'dlaczego interesuje go świat?',
      ),
      PostawaId.zbiegZPrzeszlosci: (
        'Zbieg z przeszłości',
        'co zmusiło go do ucieczki?',
      ),
      PostawaId.odkrywcaTradycji: (
        'Odkrywca tradycji',
        'dlaczego ceni związek z historią?',
      ),
      PostawaId.ezoteryk: (
        'Ezoteryk',
        'jakich tajemnic poszukuje w innym świecie?',
      ),
      PostawaId.badaczNatury: (
        'Badacz natury',
        'jakie niepokoje kryje pośród przyrody?',
      ),
      PostawaId.dandys: ('Dandys', 'co ukrywa za piękną powierzchownością?'),
      PostawaId.medium: ('Medium', 'dlaczego duchy się z nim kontaktują?'),
      PostawaId.zatrwozonyObserwator: (
        'Zatrwożony obserwator',
        'co w świecie go przeraża?',
      ),
    };
