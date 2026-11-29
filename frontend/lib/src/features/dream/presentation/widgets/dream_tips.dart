import 'dart:math';

// ─── BANCO DE DICAS PRINCIPAL (spec AionDreamTips) ────────────

class AionDreamTips {

  // Dicas para o hint card — tom prático e acolhedor
  static const List<String> cardTips = [
    'Anote palavras-chave primeiro — emoções, cores, sensações. A cena vem depois.',
    'Se ajudar, reserve um momento tranquilo para registrar o sonho.',
    'Mesmo fragmentos têm valor. "Escuridão, água, medo" já é suficiente para o Aion.',
    'Não interprete enquanto anota. Apenas descreva o que você viu e sentiu.',
    'Inclua as sensações físicas de que você se lembra.',
    'Você pode começar pela última imagem de que se lembra.',
    'Ao reler seus registros, observe semelhanças e diferenças entre os sonhos.',
    'Se só se lembrar de uma emoção, você pode registrar apenas isso.',
    'Se preferir, mantenha um caderno ao lado da cama para anotar suas lembranças.',
    'Descreva o que lembra sem se cobrar uma interpretação.',
  ];

  // Placeholders rotativos para o campo de texto
  static const List<String> textPlaceholders = [
    'Comece pelas emoções que sentiu — a cena vem depois...',
    'Mesmo fragmentos têm valor. O que você ainda lembra?',
    'Não interprete ainda. Apenas descreva o que você viu...',
    'Esta noite eu estava em...',
    'O que ficou na memória ao acordar?',
    'Uma palavra, uma cor, uma sensação — já é suficiente.',
  ];

  // Dicas para o loading — sugestões editoriais, sem atribuições não verificadas
  static const List<String> loadingTips = [
    'A interpretação é uma hipótese de leitura, aberta às suas associações.',
    'A mesma imagem pode ter sentidos diferentes em contextos diferentes.',
    'Você pode discordar da leitura e registrar sua própria reflexão.',
    'Seu relato e suas associações ajudam a contextualizar as imagens do sonho.',
  ];

  static String getRandomCardTip() =>
      cardTips[Random().nextInt(cardTips.length)];

  static String getRandomPlaceholder() =>
      textPlaceholders[Random().nextInt(textPlaceholders.length)];

  static String getRandomLoadingTip() =>
      loadingTips[Random().nextInt(loadingTips.length)];
}


// ─── BANCO DE DICAS LEGADO (compatibilidade com hint_card e loading_tip) ────

class DreamTips {

  // ── Dicas para o Hint Card (práticas, orientadas à ação)
  static const List<String> registry = [
    'Anote palavras-chave antes de qualquer coisa — emoções primeiro, cena depois.',
    'Se ajudar, reserve um momento tranquilo para registrar o sonho.',
    'Mesmo fragmentos têm valor. "Escuridão, água, medo" já é suficiente para o AION.',
    'Não interprete enquanto anota — apenas descreva o que você viu e sentiu.',
    'Inclua as sensações físicas de que você se lembra.',
    'Você pode começar pela última imagem de que se lembra.',
    'Se só se lembrar de uma emoção, você pode registrar apenas isso.',
    'Descreva o que lembra sem se cobrar uma interpretação.',
    'Ao reler seus registros, observe semelhanças e diferenças entre os sonhos.',
    'Se preferir, mantenha um caderno ao lado da cama para anotar suas lembranças.',
  ];

  // ── Placeholders rotativos do campo de texto
  static const List<String> placeholders = [
    'Comece pelas emoções que sentiu — a cena vem depois...',
    'Mesmo fragmentos têm valor. O que você viu?',
    'Não interprete ainda. Apenas descreva o que você viu e sentiu...',
    'Esta noite eu sonhei que...',
    'Descreva qualquer detalhe que ainda está presente...',
    'O que ficou na memória ao acordar? Descreva livremente...',
  ];

  // ── Dicas de loading (sugestões editoriais para reflexão)
  static const List<String> loading = [
    'A interpretação é uma hipótese de leitura, aberta às suas associações.',
    'A mesma imagem pode ter sentidos diferentes em contextos diferentes.',
    'Você pode discordar da leitura e registrar sua própria reflexão.',
    'Seu relato e suas associações ajudam a contextualizar as imagens do sonho.',
  ];
}

