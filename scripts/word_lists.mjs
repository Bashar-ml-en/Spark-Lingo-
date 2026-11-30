// Core vocabulary: 102 everyday meanings in 15 languages, written for Spark
// Lingo. Not yet checked by native speakers (the app says so). Nouns carry
// their article where that shows gender. "word/reading" gives ja and zh a
// reading. Order within each group is the same in every language.

export const GROUPS = [
  { id: 'numbers', title: 'Numbers', en: 'one two three four five six seven eight nine ten' },
  { id: 'people', title: 'People', en: 'mother father family baby friend child man woman' },
  { id: 'food', title: 'Food and drink', en: 'water bread rice egg meat fish apple tea coffee milk' },
  { id: 'home', title: 'At home', en: 'house door window table chair bed room book phone key' },
  { id: 'body', title: 'The body', en: 'head hand eye ear mouth nose foot hair' },
  { id: 'time', title: 'Time', en: 'today tomorrow yesterday now day night week month year hour' },
  { id: 'describe', title: 'Describing', en: 'big small new old good bad hot cold beautiful expensive' },
  { id: 'colours', title: 'Colours', en: 'red blue green yellow black white' },
  { id: 'verbs', title: 'Doing things', en: 'eat drink go come see speak read write sleep buy' },
  { id: 'places', title: 'Places and travel', en: 'school hospital station market street city country airport car train' },
  { id: 'nature', title: 'Nature', en: 'sky star rain sea mountain tree flower dog cat bird' },
];

const L = (s) => s.trim().split('\n').map((line) => line.trim().split(/\s*,\s*/));

export const WORDS = {
  es: L(`uno,dos,tres,cuatro,cinco,seis,siete,ocho,nueve,diez
    la madre,el padre,la familia,el bebé,el amigo,el niño,el hombre,la mujer
    el agua,el pan,el arroz,el huevo,la carne,el pescado,la manzana,el té,el café,la leche
    la casa,la puerta,la ventana,la mesa,la silla,la cama,la habitación,el libro,el teléfono,la llave
    la cabeza,la mano,el ojo,la oreja,la boca,la nariz,el pie,el pelo
    hoy,mañana,ayer,ahora,el día,la noche,la semana,el mes,el año,la hora
    grande,pequeño,nuevo,viejo,bueno,malo,caliente,frío,hermoso,caro
    rojo,azul,verde,amarillo,negro,blanco
    comer,beber,ir,venir,ver,hablar,leer,escribir,dormir,comprar
    la escuela,el hospital,la estación,el mercado,la calle,la ciudad,el país,el aeropuerto,el coche,el tren
    el cielo,la estrella,la lluvia,el mar,la montaña,el árbol,la flor,el perro,el gato,el pájaro`),
  fr: L(`un,deux,trois,quatre,cinq,six,sept,huit,neuf,dix
    la mère,le père,la famille,le bébé,l'ami,l'enfant,l'homme,la femme
    l'eau,le pain,le riz,l'œuf,la viande,le poisson,la pomme,le thé,le café,le lait
    la maison,la porte,la fenêtre,la table,la chaise,le lit,la chambre,le livre,le téléphone,la clé
    la tête,la main,l'œil,l'oreille,la bouche,le nez,le pied,les cheveux
    aujourd'hui,demain,hier,maintenant,le jour,la nuit,la semaine,le mois,l'année,l'heure
    grand,petit,nouveau,vieux,bon,mauvais,chaud,froid,beau,cher
    rouge,bleu,vert,jaune,noir,blanc
    manger,boire,aller,venir,voir,parler,lire,écrire,dormir,acheter
    l'école,l'hôpital,la gare,le marché,la rue,la ville,le pays,l'aéroport,la voiture,le train
    le ciel,l'étoile,la pluie,la mer,la montagne,l'arbre,la fleur,le chien,le chat,l'oiseau`),
  de: L(`eins,zwei,drei,vier,fünf,sechs,sieben,acht,neun,zehn
    die Mutter,der Vater,die Familie,das Baby,der Freund,das Kind,der Mann,die Frau
    das Wasser,das Brot,der Reis,das Ei,das Fleisch,der Fisch,der Apfel,der Tee,der Kaffee,die Milch
    das Haus,die Tür,das Fenster,der Tisch,der Stuhl,das Bett,das Zimmer,das Buch,das Telefon,der Schlüssel
    der Kopf,die Hand,das Auge,das Ohr,der Mund,die Nase,der Fuß,das Haar
    heute,morgen,gestern,jetzt,der Tag,die Nacht,die Woche,der Monat,das Jahr,die Stunde
    groß,klein,neu,alt,gut,schlecht,heiß,kalt,schön,teuer
    rot,blau,grün,gelb,schwarz,weiß
    essen,trinken,gehen,kommen,sehen,sprechen,lesen,schreiben,schlafen,kaufen
    die Schule,das Krankenhaus,der Bahnhof,der Markt,die Straße,die Stadt,das Land,der Flughafen,das Auto,der Zug
    der Himmel,der Stern,der Regen,das Meer,der Berg,der Baum,die Blume,der Hund,die Katze,der Vogel`),
  it: L(`uno,due,tre,quattro,cinque,sei,sette,otto,nove,dieci
    la madre,il padre,la famiglia,il neonato,l'amico,il bambino,l'uomo,la donna
    l'acqua,il pane,il riso,l'uovo,la carne,il pesce,la mela,il tè,il caffè,il latte
    la casa,la porta,la finestra,il tavolo,la sedia,il letto,la stanza,il libro,il telefono,la chiave
    la testa,la mano,l'occhio,l'orecchio,la bocca,il naso,il piede,i capelli
    oggi,domani,ieri,adesso,il giorno,la notte,la settimana,il mese,l'anno,l'ora
    grande,piccolo,nuovo,vecchio,buono,cattivo,caldo,freddo,bello,caro
    rosso,blu,verde,giallo,nero,bianco
    mangiare,bere,andare,venire,vedere,parlare,leggere,scrivere,dormire,comprare
    la scuola,l'ospedale,la stazione,il mercato,la strada,la città,il paese,l'aeroporto,la macchina,il treno
    il cielo,la stella,la pioggia,il mare,la montagna,l'albero,il fiore,il cane,il gatto,l'uccello`),
  pt: L(`um,dois,três,quatro,cinco,seis,sete,oito,nove,dez
    a mãe,o pai,a família,o bebê,o amigo,a criança,o homem,a mulher
    a água,o pão,o arroz,o ovo,a carne,o peixe,a maçã,o chá,o café,o leite
    a casa,a porta,a janela,a mesa,a cadeira,a cama,o quarto,o livro,o telefone,a chave
    a cabeça,a mão,o olho,a orelha,a boca,o nariz,o pé,o cabelo
    hoje,amanhã,ontem,agora,o dia,a noite,a semana,o mês,o ano,a hora
    grande,pequeno,novo,velho,bom,ruim,quente,frio,bonito,caro
    vermelho,azul,verde,amarelo,preto,branco
    comer,beber,ir,vir,ver,falar,ler,escrever,dormir,comprar
    a escola,o hospital,a estação,o mercado,a rua,a cidade,o país,o aeroporto,o carro,o trem
    o céu,a estrela,a chuva,o mar,a montanha,a árvore,a flor,o cachorro,o gato,o pássaro`),
  ar: L(`واحد,اثنان,ثلاثة,أربعة,خمسة,ستة,سبعة,ثمانية,تسعة,عشرة
    أم,أب,عائلة,رضيع,صديق,طفل,رجل,امرأة
    ماء,خبز,أرز,بيضة,لحم,سمك,تفاحة,شاي,قهوة,حليب
    بيت,باب,نافذة,طاولة,كرسي,سرير,غرفة,كتاب,هاتف,مفتاح
    رأس,يد,عين,أذن,فم,أنف,قدم,شعر
    اليوم,غدا,أمس,الآن,يوم,ليلة,أسبوع,شهر,سنة,ساعة
    كبير,صغير,جديد,قديم,جيد,سيئ,حار,بارد,جميل,غال
    أحمر,أزرق,أخضر,أصفر,أسود,أبيض
    يأكل,يشرب,يذهب,يأتي,يرى,يتكلم,يقرأ,يكتب,ينام,يشتري
    مدرسة,مستشفى,محطة,سوق,شارع,مدينة,بلد,مطار,سيارة,قطار
    سماء,نجمة,مطر,بحر,جبل,شجرة,زهرة,كلب,قطة,طائر`),
  ja: L(`一/いち,二/に,三/さん,四/よん,五/ご,六/ろく,七/なな,八/はち,九/きゅう,十/じゅう
    母/はは,父/ちち,家族/かぞく,赤ちゃん/あかちゃん,友達/ともだち,子供/こども,男/おとこ,女/おんな
    水/みず,パン,ご飯/ごはん,卵/たまご,肉/にく,魚/さかな,りんご,お茶/おちゃ,コーヒー,牛乳/ぎゅうにゅう
    家/いえ,ドア,窓/まど,テーブル,椅子/いす,ベッド,部屋/へや,本/ほん,電話/でんわ,鍵/かぎ
    頭/あたま,手/て,目/め,耳/みみ,口/くち,鼻/はな,足/あし,髪/かみ
    今日/きょう,明日/あした,昨日/きのう,今/いま,日/ひ,夜/よる,週/しゅう,月/つき,年/とし,時間/じかん
    大きい/おおきい,小さい/ちいさい,新しい/あたらしい,古い/ふるい,良い/よい,悪い/わるい,暑い/あつい,寒い/さむい,美しい/うつくしい,高い/たかい
    赤い/あかい,青い/あおい,緑/みどり,黄色い/きいろい,黒い/くろい,白い/しろい
    食べる/たべる,飲む/のむ,行く/いく,来る/くる,見る/みる,話す/はなす,読む/よむ,書く/かく,寝る/ねる,買う/かう
    学校/がっこう,病院/びょういん,駅/えき,市場/いちば,通り/とおり,町/まち,国/くに,空港/くうこう,車/くるま,電車/でんしゃ
    空/そら,星/ほし,雨/あめ,海/うみ,山/やま,木/き,花/はな,犬/いぬ,猫/ねこ,鳥/とり`),
  zh: L(`一/yī,二/èr,三/sān,四/sì,五/wǔ,六/liù,七/qī,八/bā,九/jiǔ,十/shí
    妈妈/māma,爸爸/bàba,家庭/jiātíng,婴儿/yīng'ér,朋友/péngyou,孩子/háizi,男人/nánrén,女人/nǚrén
    水/shuǐ,面包/miànbāo,米饭/mǐfàn,鸡蛋/jīdàn,肉/ròu,鱼/yú,苹果/píngguǒ,茶/chá,咖啡/kāfēi,牛奶/niúnǎi
    房子/fángzi,门/mén,窗户/chuānghu,桌子/zhuōzi,椅子/yǐzi,床/chuáng,房间/fángjiān,书/shū,电话/diànhuà,钥匙/yàoshi
    头/tóu,手/shǒu,眼睛/yǎnjing,耳朵/ěrduo,嘴/zuǐ,鼻子/bízi,脚/jiǎo,头发/tóufa
    今天/jīntiān,明天/míngtiān,昨天/zuótiān,现在/xiànzài,天/tiān,晚上/wǎnshang,星期/xīngqī,月/yuè,年/nián,小时/xiǎoshí
    大/dà,小/xiǎo,新/xīn,旧/jiù,好/hǎo,坏/huài,热/rè,冷/lěng,漂亮/piàoliang,贵/guì
    红色/hóngsè,蓝色/lánsè,绿色/lǜsè,黄色/huángsè,黑色/hēisè,白色/báisè
    吃/chī,喝/hē,去/qù,来/lái,看见/kànjiàn,说/shuō,读/dú,写/xiě,睡觉/shuìjiào,买/mǎi
    学校/xuéxiào,医院/yīyuàn,车站/chēzhàn,市场/shìchǎng,街/jiē,城市/chéngshì,国家/guójiā,机场/jīchǎng,汽车/qìchē,火车/huǒchē
    天空/tiānkōng,星星/xīngxing,雨/yǔ,海/hǎi,山/shān,树/shù,花/huā,狗/gǒu,猫/māo,鸟/niǎo`),
  ko: L(`하나,둘,셋,넷,다섯,여섯,일곱,여덟,아홉,열
    어머니,아버지,가족,아기,친구,아이,남자,여자
    물,빵,밥,달걀,고기,생선,사과,차,커피,우유
    집,문,창문,탁자,의자,침대,방,책,전화,열쇠
    머리,손,눈,귀,입,코,발,머리카락
    오늘,내일,어제,지금,날,밤,주,달,해,시간
    크다,작다,새롭다,오래되다,좋다,나쁘다,덥다,춥다,아름답다,비싸다
    빨간색,파란색,초록색,노란색,검은색,흰색
    먹다,마시다,가다,오다,보다,말하다,읽다,쓰다,자다,사다
    학교,병원,역,시장,거리,도시,나라,공항,자동차,기차
    하늘,별,비,바다,산,나무,꽃,개,고양이,새`),
  ru: L(`один,два,три,четыре,пять,шесть,семь,восемь,девять,десять
    мать,отец,семья,младенец,друг,ребёнок,мужчина,женщина
    вода,хлеб,рис,яйцо,мясо,рыба,яблоко,чай,кофе,молоко
    дом,дверь,окно,стол,стул,кровать,комната,книга,телефон,ключ
    голова,рука,глаз,ухо,рот,нос,нога,волосы
    сегодня,завтра,вчера,сейчас,день,ночь,неделя,месяц,год,час
    большой,маленький,новый,старый,хороший,плохой,горячий,холодный,красивый,дорогой
    красный,синий,зелёный,жёлтый,чёрный,белый
    есть,пить,идти,приходить,видеть,говорить,читать,писать,спать,купить
    школа,больница,станция,рынок,улица,город,страна,аэропорт,машина,поезд
    небо,звезда,дождь,море,гора,дерево,цветок,собака,кошка,птица`),
  hi: L(`एक,दो,तीन,चार,पाँच,छह,सात,आठ,नौ,दस
    माँ,पिता,परिवार,शिशु,दोस्त,बच्चा,आदमी,औरत
    पानी,रोटी,चावल,अंडा,मांस,मछली,सेब,चाय,कॉफ़ी,दूध
    घर,दरवाज़ा,खिड़की,मेज़,कुर्सी,बिस्तर,कमरा,किताब,फ़ोन,चाबी
    सिर,हाथ,आँख,कान,मुँह,नाक,पैर,बाल
    आज,आने वाला कल,बीता हुआ कल,अभी,दिन,रात,सप्ताह,महीना,साल,घंटा
    बड़ा,छोटा,नया,पुराना,अच्छा,बुरा,गरम,ठंडा,सुंदर,महँगा
    लाल,नीला,हरा,पीला,काला,सफ़ेद
    खाना,पीना,जाना,आना,देखना,बोलना,पढ़ना,लिखना,सोना,ख़रीदना
    स्कूल,अस्पताल,स्टेशन,बाज़ार,सड़क,शहर,देश,हवाई अड्डा,गाड़ी,रेलगाड़ी
    आसमान,तारा,बारिश,समुद्र,पहाड़,पेड़,फूल,कुत्ता,बिल्ली,पक्षी`),
  th: L(`หนึ่ง,สอง,สาม,สี่,ห้า,หก,เจ็ด,แปด,เก้า,สิบ
    แม่,พ่อ,ครอบครัว,ทารก,เพื่อน,เด็ก,ผู้ชาย,ผู้หญิง
    น้ำ,ขนมปัง,ข้าว,ไข่,เนื้อ,ปลา,แอปเปิล,ชา,กาแฟ,นม
    บ้าน,ประตู,หน้าต่าง,โต๊ะ,เก้าอี้,เตียง,ห้อง,หนังสือ,โทรศัพท์,กุญแจ
    หัว,มือ,ตา,หู,ปาก,จมูก,เท้า,ผม
    วันนี้,พรุ่งนี้,เมื่อวาน,ตอนนี้,วัน,กลางคืน,สัปดาห์,เดือน,ปี,ชั่วโมง
    ใหญ่,เล็ก,ใหม่,เก่า,ดี,ไม่ดี,ร้อน,หนาว,สวย,แพง
    สีแดง,สีน้ำเงิน,สีเขียว,สีเหลือง,สีดำ,สีขาว
    กิน,ดื่ม,ไป,มา,เห็น,พูด,อ่าน,เขียน,นอน,ซื้อ
    โรงเรียน,โรงพยาบาล,สถานี,ตลาด,ถนน,เมือง,ประเทศ,สนามบิน,รถยนต์,รถไฟ
    ท้องฟ้า,ดาว,ฝน,ทะเล,ภูเขา,ต้นไม้,ดอกไม้,หมา,แมว,นก`),
  ms: L(`satu,dua,tiga,empat,lima,enam,tujuh,lapan,sembilan,sepuluh
    ibu,bapa,keluarga,bayi,kawan,kanak-kanak,lelaki,perempuan
    air,roti,nasi,telur,daging,ikan,epal,teh,kopi,susu
    rumah,pintu,tingkap,meja,kerusi,katil,bilik,buku,telefon,kunci
    kepala,tangan,mata,telinga,mulut,hidung,kaki,rambut
    hari ini,esok,semalam,sekarang,hari,malam,minggu,bulan,tahun,jam
    besar,kecil,baru,lama,baik,buruk,panas,sejuk,cantik,mahal
    merah,biru,hijau,kuning,hitam,putih
    makan,minum,pergi,datang,nampak,bercakap,membaca,menulis,tidur,membeli
    sekolah,hospital,stesen,pasar,jalan,bandar,negara,lapangan terbang,kereta,kereta api
    langit,bintang,hujan,laut,gunung,pokok,bunga,anjing,kucing,burung`),
  tl: L(`isa,dalawa,tatlo,apat,lima,anim,pito,walo,siyam,sampu
    nanay,tatay,pamilya,sanggol,kaibigan,bata,lalaki,babae
    tubig,tinapay,kanin,itlog,karne,isda,mansanas,tsaa,kape,gatas
    bahay,pinto,bintana,mesa,upuan,kama,kuwarto,libro,telepono,susi
    ulo,kamay,mata,tainga,bibig,ilong,paa,buhok
    ngayong araw,bukas,kahapon,ngayon,araw,gabi,linggo,buwan,taon,oras
    malaki,maliit,bago,luma,mabuti,masama,mainit,malamig,maganda,mahal
    pula,asul,berde,dilaw,itim,puti
    kumain,uminom,pumunta,dumating,makita,magsalita,magbasa,magsulat,matulog,bumili
    paaralan,ospital,istasyon,palengke,kalye,lungsod,bansa,paliparan,kotse,tren
    langit,bituin,ulan,dagat,bundok,puno,bulaklak,aso,pusa,ibon`),
};
// English is learned from Malay.
WORDS.en = GROUPS.map((g) => g.en.split(' '));
