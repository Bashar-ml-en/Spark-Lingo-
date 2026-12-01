// Words that make a sentence unsuitable for a general-audience course. Each
// side of a pair is checked in its own language, because a mild translation
// can hide a vulgar original. These lists have not been checked by native
// speakers; a wrong entry only removes a sentence.

const stem = (s) => `${s}\\p{L}*`;
const stems = (text) => text.trim().split(/\s+/).map(stem);
const exact = (text) => text.trim().split(/\s+/);

// Spaced scripts: stems match at the start of a word, exact words on their own.
const WORDS = {
  en: [
    ...stems(`fuck shit damn bitch bastard asshole kill murder shoot gun stab bomb weapon blood sex rape kiss drug cigarette
      idiot moron hate arrest steal stole rob pray breast boob nipple penis vagina prostitut whore slut hooker brothel porn orgasm
      erotic condom piss pistol rifle bullet alcohol beating strangl tortur heroin opium terroris nazi hitler massacre slave
      nigg faggot retard cunt kidnap assassin cannabis suicid underwear panties molest pervert`),
    ...exact(`ass arse crap hell shot knife dead die died dies dying death corpse naked nude drunk beer wine vodka whisky whiskey
      booze cocaine marijuana smoke smoking stupid ugly fat loser dumb prison jail thief hit hurt beat beats beaten war enemy god
      devil church religion dick dicks cock cocks pussy tits butt butts poop fart farts farted turd drunkard hanged`),
    'shut up', 'slept with', 'sleep with (?:me|him|her|you|them)', 'make love', 'screw you', 'suck(?:s|ed)? (?:my|his|it)',
  ],
  es: [...stems('mierd joder jodid cabron cabrón gilipoll pendej ching maricon maricón prostitut pistol follar follam'), ...exact('puta putas puto putos coño polla verga culo culos carajo zorra hostia')],
  fr: [...stems('merd putain connard connass conneri encul couille salop salaud foutr foutu chier chiant pédé nique prostitu pistolet'), ...exact('pute putes con conne cons bite bites cul culs bordel')],
  de: [...stems('scheiß scheiss arsch fick hure schlampe fotze wichs kacke pisse nutte pistole prostituiert'), stem('verarsch'), stem('(?:leck|mords|klug)scheiß'), ...exact('titten')],
  it: [...stems('cazz merd stronz puttan coglion frocio froci prostitut pistol incul bastard'), ...exact('vaffanculo culo culi troia troie minchia fica')],
  pt: [...stems('merd caralh foder prostitut pistol bucet'), ...exact('porra foda fodas puta putas puto cu bunda viado viados cacete bosta')],
  ru: [...stems('хуй хуе хуё хуя пизд бля ебат ебан ёбан дерьм говн жоп шлюх проститут пистолет мудак пидор педик срать насрать сук[аиу]'), ...exact('ебу ебет ебёт')],
  ms: stems('pondan sundal pelacur puki pukimak celaka bangsat lancau kongkek pistol jahanam'),
  tl: [...stems('putang tarantado kantot pokpok hindot baril'), ...exact('puta gago gaga ulol titi puke tae bobo tanga leche')],
  ar: ['(?:ال|و)?(?:كس|زب|خرا|نيك|طيز|خول)', ...['شرموط', 'قحب', 'عاهر', 'داعر', 'مسدس', 'منيوك'].map((s) => `(?:ال|و)?${stem(s)}`)],
  hi: ['चूत', 'लंड', 'लण्ड', 'रंडी', 'गांड', 'कुतिया', 'हरामी', 'वेश्या', 'पिस्तौल'].map((s) => `${s}[\\p{L}\\p{M}]*`).concat(['भोसड़', 'मादरचोद', 'बहनचोद', 'चोद'].map((s) => `${s}[\\p{L}\\p{M}]*`)),
};

// Scripts without spaces, and Korean endings: matched anywhere.
const ANYWHERE = {
  ja: /くそ[っ！!。]|クソ|糞|ちんこ|チンコ|まんこ|マンコ|売春|娼婦|淫|セックス|おっぱい|ファック|拳銃|死ね|乳首/,
  zh: /操你|肏|他妈的|你妈的|屌|鸡巴|婊子|妓女|傻[逼屄]|狗屎|狗娘|性交|做爱|手枪|乳房|强奸|强暴|屁股/,
  ko: /똥|씨발|시발[^점역]|좆|존나|개새끼|지랄|창녀|매춘|섹스|권총|강간|자지를|젖꼭지/,
  th: /ควย|เย็ด|เหี้ย|อีดอก|โสเภณี|ปืน|ข่มขืน|ส้นตีน/,
};

const RE = Object.fromEntries(Object.entries(WORDS).map(([c, list]) => [c, new RegExp(`(?<![\\p{L}\\p{M}])(?:${list.join('|')})(?![\\p{L}\\p{M}])`, 'iu')]));

export const isUnsafe = (code, text) => (RE[code] ?? ANYWHERE[code])?.test(text) ?? false;
