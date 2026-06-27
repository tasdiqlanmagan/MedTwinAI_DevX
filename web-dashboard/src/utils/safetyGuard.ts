// Loyiha DevX jamoasi tomonidan tuzildi!!!
export const bannedDiagnosisPhrases = [
  'saraton',
  'rak',
  'o\'sma',
  'malignant',
  'insult',
  'infarkt',
  'stroke',
  'infarction',
  'o\'lim',
  'death',
  'diabetik koma',
  'koma',
  'gangrena',
  'tuberculosis',
  'sil kasalligi',
  'shizofreniya',
  'limfoma'
];

export function validatePatientFacingText(text: string): { isValid: boolean; flaggedWord?: string } {
  const normalizedText = text.toLowerCase();
  for (const phrase of bannedDiagnosisPhrases) {
    if (normalizedText.includes(phrase.toLowerCase())) {
      return { isValid: false, flaggedWord: phrase };
    }
  }
  return { isValid: true };
}

export function sanitizePatientFacingText(text: string): string {
  let sanitized = text;
  
  // Replace scary terms with milder, clinician-oriented guidance
  sanitized = sanitized.replace(/(saraton|rak|o'sma)/gi, "qo'shimcha tekshiruv talab qiladigan o'zgarishlar");
  sanitized = sanitized.replace(/(insult|stroke)/gi, "miya qon aylanishining o'tkir o'zgarishlari xavfi");
  sanitized = sanitized.replace(/(infarkt|infarction)/gi, "yurak qon-tomir tizimining o'tkir buzilishi xavfi");
  sanitized = sanitized.replace(/(o'lim|o‘lim|death)/gi, "tibbiy nazorat talab qiladigan jiddiy asoratlar");
  sanitized = sanitized.replace(/(koma)/gi, "og'ir holatlar");
  
  return sanitized;
}
