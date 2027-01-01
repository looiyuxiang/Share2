import '../money/categories.dart';
import 'strings_en.dart';

/// Bahasa Melayu, everyday words a pasar malam seller uses. Full BM: no
/// English mixed in, except names (DuitNow, WhatsApp, QR, PIN, PDF, CSV, SST).
/// No line here may promise sellers more earnings: facts and working only.
class WordsMs implements WordsEn {
  const WordsMs();

  @override
  String get appName => 'Share2 Money';

  // Tabs
  @override
  String get tabStall => 'Gerai';
  @override
  String get tabMoney => 'Duit';
  @override
  String get tabAdd => 'Tambah';
  @override
  String get tabCalendar => 'Kalendar';
  @override
  String get tabMe => 'Saya';

  // Common
  @override
  String get save => 'Simpan';
  @override
  String get cancel => 'Batal';
  @override
  String get delete => 'Padam';
  @override
  String get edit => 'Ubah';
  @override
  String get enterAmount => 'Isi jumlah';
  @override
  String get amountHint => 'Taip jumlah seperti 12.50';
  @override
  String get moreThanZero => 'Isi lebih daripada RM0.00';
  @override
  String get enterNumber => 'Isi nombor bulat';
  @override
  String get somethingWrong => 'Ada masalah. Sila cuba lagi.';

  // Stall: setup
  @override
  String get stallTitle => 'Malam ini';
  @override
  String get stallEmpty => 'Untung atau rugi setiap malam';
  @override
  String get stallEmptyHint =>
      'Isi butiran gerai anda sekali sahaja. Kemudian setiap malam: mula, '
      'tutup gerai, dan lihat untung atau rugi.';
  @override
  String get setUpStall => 'Sediakan gerai saya';
  @override
  String get trySample => 'atau cuba gerai contoh';
  @override
  String get setupTitle => 'Gerai anda';
  @override
  String get stallNameLabel => 'Nama gerai';
  @override
  String get productLabel => 'Anda jual apa?';
  @override
  String get productHint => 'Contohnya: matcha, burger, kuih';
  @override
  String get placesTitle => 'Tempat anda berniaga';
  @override
  String get placesHint =>
      'Tambah setiap pasar malam dan sewa tapak untuk satu malam. Bayar ikut '
      'bulan atau tahun? Bahagi dengan bilangan malam anda.';
  @override
  String get placeName => 'Tempat';
  @override
  String get stallFee => 'Sewa tapak satu malam';
  @override
  String get addPlace => 'Tambah tempat lain';
  @override
  String get removePlace => 'Buang tempat';
  @override
  String get needStallName => 'Beri nama untuk gerai anda';

  // Jadual
  @override
  String get editStallHint => 'Tempat, sewa tapak, hari dan peringatan tutup';
  @override
  String get jadualDays => 'Hari apa anda berniaga di sini? (jadual)';
  @override
  String get closesAt => 'Tutup pukul';
  @override
  String get setClosing => 'Tetapkan masa tutup';
  @override
  String get clearClosing => 'Tiada masa tutup';
  @override
  String get closingReminder => 'Ingatkan saya kira sebelum tutup';
  @override
  String get closingReminderHelp =>
      '30 minit sebelum setiap masa tutup pada hari jadual anda. Hanya di '
      'telefon ini.';
  @override
  String get closingReminderNeedsJadual =>
      'Pilih hari dan masa tutup untuk satu tempat dahulu.';
  @override
  String get onTimeAsk => 'Bunyi tepat pada masanya?';
  @override
  String get onTimeWhy =>
      'Android mungkin membunyikan peringatan ini lewat sehingga 1 jam, selepas anda tutup. Supaya ia berbunyi tepat, hidupkan suis untuk Share2 Money di halaman seterusnya.';
  @override
  String get notNow => 'Bukan sekarang';
  @override
  String get openSettings => 'Buka tetapan';
  @override
  String get reminderOff =>
      'Pemberitahuan Share2 Money dimatikan. Hidupkan dalam tetapan telefon '
      'untuk dapat peringatan.';
  @override
  String get reminderTitle => 'Dah nak tutup?';
  @override
  String reminderBody(List<String> places) =>
      '${places.join(' dan ')} tutup dalam 30 minit. Kira duit dalam kotak '
      'dan kemas dalam Share2 Money untuk lihat untung atau rugi.';
  @override
  String get reminderChannel => 'Masa tutup';
  @override
  String get reminderChannelHelp =>
      'Peringatan sebelum pasar tutup, pada hari jadual anda';
  @override
  String tonightOnJadual(String places) => 'Malam ni: $places';
  @override
  String closesAtText(String time) => 'tutup $time';
  @override
  List<String> get weekdayShort => const [
    'Isn',
    'Sel',
    'Rab',
    'Kha',
    'Jum',
    'Sab',
    'Ahd',
  ];
  @override
  List<String> get weekdayLong => const [
    'Isnin',
    'Selasa',
    'Rabu',
    'Khamis',
    'Jumaat',
    'Sabtu',
    'Ahad',
  ];

  // Stall: tonight
  @override
  String get readyTonight => 'Sedia berniaga malam ini?';
  @override
  String get startSelling => 'Mula berniaga';
  @override
  String get packUp => 'Tutup gerai';
  @override
  String get anotherStall => 'Satu lagi gerai malam ini';
  @override
  String sellingAt(String place, String time) =>
      place.isEmpty ? 'Berniaga sejak $time' : 'Berniaga di $place sejak $time';
  @override
  String get startedYesterday => 'Dimulakan pada malam sebelum ini';
  @override
  String get tapForWorking => 'Tekan untuk lihat kiraan penuh';
  @override
  String get lastNights => 'Malam-malam lepas';
  @override
  String get noNightsYet =>
      'Malam anda dipaparkan di sini selepas anda tutup gerai.';
  @override
  String get report => 'Laporan';
  @override
  String get reportHint =>
      'Tempat terbaik, naik turun jualan dan stok yang sedang diguna';
  @override
  String get boughtStock => 'Beli stok';
  @override
  String get boughtStockHint =>
      'Bahagikan kos belian pukal ikut bilangan malam ia tahan';
  @override
  String paymentsToCheck(int n) => '$n bayaran untuk disemak';
  @override
  String get clearSample => 'Kosongkan gerai contoh';
  @override
  String get sampleNote => 'Anda sedang melihat gerai contoh.';

  // Start selling
  @override
  String get wherePlace => 'Anda berniaga di mana?';
  @override
  String get noPlace => 'Tempat lain';
  @override
  String get floatStart => 'Duit pecahan';
  @override
  String get floatStartHelp => 'Kira duit sebelum jualan pertama.';
  @override
  String get runBy => 'Siapa yang jaga gerai?';
  @override
  String get runByHint => 'Biarkan kosong jika anda sendiri';

  // Fix a stall
  @override
  String get editStallTitle => 'Betulkan gerai ini';
  @override
  String get floatEnd => 'Duit dalam kotak sekarang';
  @override
  String get floatEndHelp => 'Kira semua, termasuk duit pecahan.';
  @override
  String get soldLabel => 'Bilangan terjual';
  @override
  String get soldHelp =>
      'Tidak wajib. Untuk lihat harga dan untung bagi setiap satu.';
  @override
  String get cashForSupplies => 'Dibayar dari kotak malam ini';
  @override
  String get cashForSuppliesHelp => 'Ais, gas dan sebagainya.';
  @override
  String get cashTaken => 'Tunai yang anda ambil untuk diri sendiri';
  @override
  String get cashTakenHelp => 'Ia hasil jualan, jadi dikira sebagai jualan.';
  @override
  String get deleteStall => 'Padam gerai ini';
  @override
  String get deleteStallAsk => 'Padam gerai ini dan semua angkanya?';

  // Easy stall night: one question on each screen
  @override
  String get back => 'Kembali';
  @override
  String get next => 'Seterusnya';
  @override
  String get done => 'Siap';
  @override
  String get fix => 'Betulkan';
  @override
  String get numberPoint => 'Titik';
  @override
  String lastNightOut(String day, String result) =>
      'Kali terakhir berniaga: $day, $result';
  @override
  String feeLine(String fee) => 'Sewa tapak $fee';
  @override
  String get newPlace => 'Tempat baharu';
  @override
  String startWith(String amount) => 'Duit pecahan $amount';
  @override
  String get floatSame => 'Duit dalam kotak, sama seperti kali lepas';
  @override
  String get floatSet => 'Duit dalam kotak';
  @override
  String get floatAsk => 'Berapa duit pecahan?';
  @override
  String get stallMore => 'Malam lepas, laporan dan stok';
  @override
  String get whichStall => 'Gerai yang mana?';
  @override
  String packUpStep(int n) => 'Tutup gerai, $n daripada 4';
  @override
  String cashAskHelp(String start) =>
      'Kira semua, termasuk duit pecahan $start.';
  @override
  String cashLow(String start) =>
      'Ini kurang daripada duit pecahan $start. Sudah kira semua?';
  @override
  String get qrAsk => 'Berapa duit QR malam ini?';
  @override
  String get qrAskHelp =>
      'Lihat jumlahnya dalam e-dompet atau aplikasi bank anda.';
  @override
  String qrAskHave(int n, String sum) =>
      'Anda sudah tambah $n bayaran, $sum. Taip jumlah untuk seluruh malam, termasuk bayaran itu.';
  @override
  String qrAskAgain(String sum) =>
      'Tadi anda taip $sum untuk malam ini. Taip jumlah untuk semua gerai anda.';
  @override
  String qrTooLow(String sum) =>
      'Anda sudah tambah bayaran QR $sum, jadi jumlahnya tidak boleh kurang.';
  @override
  String get noQrTonight => 'Tiada QR malam ini';
  @override
  String get paidAsk => 'Ada bayar apa-apa dari kotak?';
  @override
  String get paidAskHelp => 'Ais, gas, beg plastik. Ia dikira sebagai kos.';
  @override
  String get paidAskHelpFee => 'Ais, gas, upah pembantu. Bukan sewa tapak.';
  @override
  String feeFromBox(String fee) => 'Sewa tapak $fee dibayar dari kotak';
  @override
  String get nothingPaid => 'Tiada bayaran';
  @override
  String get goodsAsk => 'Berapa modal barang malam ini?';
  @override
  String get goodsAskHelp =>
      'Ayam, beras, cawan, atau barang yang dijual. Jangan masukkan apa yang dibayar dari kotak.';
  @override
  String goodsStock(String sum) =>
      'Stok yang dibeli ($sum malam ini) sudah dikira.';
  @override
  String goodsLast(String sum) => 'Kali lepas: $sum.';
  @override
  String get noGoods => 'Tiada modal lain';
  @override
  String get seeResult => 'Lihat hasil';
  @override
  String tonightIs(bool loss) => loss ? 'Rugi malam ini' : 'Untung malam ini';
  @override
  String resultIs(String word) => '$word = jualan − kos';
  @override
  String get nightSaved => 'Sudah disimpan. Ada dalam kalendar juga.';
  @override
  String get addDetails => 'Tambah bilangan terjual atau butiran lain';
  @override
  String get qrTotalLabel => 'Duit QR masuk, seluruh malam';
  @override
  String get qrTotalHelp => 'Semua gerai anda sekali.';
  @override
  String qrUsesTotal(String total, String sum, int n) =>
      'QR $total = jumlah yang anda taip. $n bayaran di bawah ($sum) sudah termasuk, jadi tidak ditambah lagi.';
  @override
  String qrUsesPayments(String total, String sum, int n) =>
      'QR $sum = $n bayaran di bawah. Ini lebih daripada jumlah yang anda taip ($total), jadi jumlah itu tidak digunakan.';
  @override
  String inTotalAsk(String total) =>
      'Anda taip jumlah QR $total untuk malam ini. Bayaran ini sudah termasuk?';
  @override
  String get inTotalYes => 'Sudah termasuk';
  @override
  String get inTotalNo => 'Tambah lagi';

  // Night detail
  @override
  String get nightTitle => 'Malam';
  @override
  String get notSelling => 'Tidak berniaga malam ini';
  @override
  String get notSellingHelp =>
      'Angka gerai tidak dikira dalam untung dan rugi, tetapi masih disimpan. '
      'Kos yang dibayar melalui QR masih dikira.';
  @override
  String get restDay => 'Hari rehat';
  @override
  String get whyRest => 'Kenapa? (pilihan)';
  @override
  String get hujan => 'Hujan';
  @override
  String get takBuka => 'Tak buka';
  @override
  String get restHujan => 'Hari rehat: hujan';
  @override
  String get restTakBuka => 'Hari rehat: tak buka';
  @override
  String get addMissedNight => 'Tambah gerai untuk malam ini';
  @override
  String get addMissedNightHelp =>
      'Terlupa mula? Tambah sekarang dengan duit yang anda kira.';
  @override
  String get cashSalesLabel => 'Jualan tunai';
  @override
  String get qrSalesLabel => 'Jualan QR';
  @override
  String get salesLabel => 'Jualan';
  @override
  String get costsLabel => 'Kos';
  @override
  String get stallFees => 'Sewa tapak';
  @override
  String get suppliesCash => 'Dibayar dari kotak';
  @override
  String get goodsCost => 'Modal barang';
  @override
  String get qrOut => 'Dibayar melalui QR';
  @override
  String get stockUsed => 'Stok diguna';
  @override
  String get otherCosts => 'Kos lain';
  @override
  String get splitBySold =>
      'Duit QR dan kos bersama dibahagi ikut bilangan terjual';
  @override
  String get splitByCash =>
      'Duit QR dan kos bersama dibahagi ikut jualan tunai';
  @override
  String get qrPayments => 'Bayaran QR';
  @override
  String get qrToCheck => 'Perlu disemak';
  @override
  String get qrChecked => 'Sudah disemak';
  @override
  String get qrHow =>
      'Bayaran perniagaan dikira dalam untung malam itu. Bayaran peribadi '
      'tidak masuk kiraan gerai dan dipaparkan di Duit.';
  @override
  String get noQr =>
      'Belum ada bayaran QR. Ia datang dari penyata e-dompet atau bank yang '
      'anda muat naik di Duit, atau tambah satu di sini.';
  @override
  String get allChecked => 'Semua sudah disemak.';
  @override
  String get addQr => 'Tambah bayaran QR';
  @override
  String get customerPaid => 'Pelanggan bayar saya';
  @override
  String get iPaid => 'Saya bayar';
  @override
  String get whatForOptional => 'Untuk apa? (tidak wajib)';
  @override
  String get time => 'Masa';
  @override
  String get markBusiness => 'Perniagaan';
  @override
  String get markPersonal => 'Peribadi';
  @override
  String get guessedBusiness => 'Dikira sebagai perniagaan (tekaan)';
  @override
  String get deleteQr => 'Padam bayaran ini';
  @override
  String get deleteQrAsk => 'Padam bayaran ini?';
  @override
  String get fromStatement => 'dari penyata';
  @override
  String maybeSame(String what) =>
      'Nampak sama dengan bayaran yang sudah ada: $what. Tambah juga?';
  @override
  String get addAnyway => 'Tambah juga';
  @override
  String get business => 'Perniagaan';
  @override
  String get personal => 'Peribadi';
  @override
  String get nothingThisNight => 'Tiada rekod untuk malam ini.';

  // Bought stock
  @override
  String get stockTitle => 'Beli stok';
  @override
  String get stockName => 'Anda beli apa?';
  @override
  String get stockNameHint => 'Contohnya: serbuk matcha 1kg';
  @override
  String get stockCost => 'Jumlah kos';
  @override
  String get stockNights => 'Tahan untuk berapa malam?';
  @override
  String get stockBoughtOn => 'Dibeli pada';
  @override
  String stockPreview(String per, String cost, int nights) =>
      '$per semalam = $cost ÷ $nights malam';
  @override
  String get stockSaved =>
      'Disimpan. Kos dibahagikan kepada malam-malam tersebut.';

  // Report
  @override
  String get reportTitle => 'Laporan';
  @override
  String get bestSpots => 'Tempat terbaik';
  @override
  String get bestSpotsSub => 'purata untung semalam';
  @override
  String get bestSpotsHow =>
      'Purata = jumlah untung di tempat itu ÷ bilangan malam di situ.';
  @override
  String get bestSpotsEmpty =>
      'Pilih tempat semasa mula berniaga, dan tempat anda dipaparkan di sini.';
  @override
  String get noPlaceSet => 'Tempat tidak dipilih';
  @override
  String nightsCount(int n) => '$n malam';
  @override
  String soldPerNight(int n) => '$n terjual semalam';
  @override
  String get trend => 'Naik turun jualan';
  @override
  String get trendSub => '4 minggu lepas';
  @override
  String get trendEmpty =>
      'Selepas kira-kira 8 minggu berniaga, bahagian ini tunjuk sama ada '
      'jualan naik atau turun.';
  @override
  String get stockInUse => 'Stok sedang diguna';
  @override
  String get stockInUseEmpty =>
      'Ada beli barang secara pukal? Tambah di sini dan kosnya dibahagi ikut '
      'bilangan malam ia tahan.';
  @override
  String stockUsedOf(int used, int nights) => 'guna $used daripada $nights';

  // Money
  @override
  String get moneyTitle => 'Bulan ini';
  @override
  String get moneyEmptyTitle => 'Jom lihat ke mana duit anda pergi';
  @override
  String get moneyEmptyHint =>
      'Mula sedikit demi sedikit. Tambah belanja hari ini sendiri, atau muat '
      'naik satu penyata bank.';
  @override
  String get trySampleMoney => 'atau cuba dengan penyata contoh';
  @override
  String get sampleMoneyLoaded =>
      'Penyata contoh Maybank dan TNG eWallet untuk 3 bulan sudah dimasukkan';
  @override
  String get sampleMoneyBanner => 'Anda sedang melihat penyata contoh.';
  @override
  String get clearSampleMoney => 'Kosongkan contoh';
  @override
  String get spent => 'Belanja';
  @override
  String get moneyMore => 'Ke mana duit pergi, penyata';
  @override
  String get spendAsk => 'Berapa?';
  @override
  String get spendAskHelp => 'Belanja anda sendiri, bukan belanja gerai.';
  @override
  String spendWhat(String amount) => '$amount untuk apa?';
  @override
  String incomeWhat(String amount) => '$amount dari mana?';
  @override
  String oneTapSaves(String day) => 'Satu tekan terus simpan untuk $day.';
  @override
  String get addNote => 'Tambah nota';
  @override
  String get note => 'Nota';
  @override
  String get isMoneyIn => 'Ini duit masuk';
  @override
  String savedAs(String what, String amount) => 'Disimpan: $what $amount';

  // Add spending, for the stall
  @override
  String get forMyStall => 'Untuk gerai saya';
  @override
  String get forMyStallHelp =>
      'Dibayar dengan duit sendiri, bukan dari kotak. Ditolak daripada untung malam itu.';
  @override
  String stallCostSaved(String amount, String from) =>
      'Disimpan sebagai kos gerai: $amount. Dikira pada malam berniaga pertama mulai $from. Jangan masukkan lagi semasa tutup gerai.';
  @override
  String get stallGoods => 'Barang untuk gerai';
  @override
  String removeCostAsk(String what) =>
      '$what: buang kos ini? Malam lain yang berkongsi kosnya juga akan berubah.';

  @override
  String get undo => 'Buat asal';
  @override
  String get moneyIn => 'Duit masuk';
  @override
  String get moneyOut => 'Duit keluar';
  @override
  String netWorking(String net, String inn, String out) =>
      'Bersih $net = masuk $inn − keluar $out';
  @override
  String get topUpsNote =>
      'Tambah nilai, baris yang anda ketepikan dan bayaran gerai tidak dikira.';
  @override
  String get whereItWent => 'Ke mana duit pergi';
  @override
  String percentWorking(String total) => '% = kategori ÷ jumlah belanja $total';
  @override
  String get noSpendingMonth => 'Tiada belanja bulan ini.';
  @override
  String get recent => 'Terkini';
  @override
  String get seeAll => 'Lihat semua';
  @override
  String get nothingYet => 'Belum ada apa-apa di sini.';
  @override
  String get allTransactions => 'Semua transaksi';
  @override
  String get theNumbers => 'Angka-angka';
  @override
  String get theNumbersHint => 'Fakta bulan ini, dengan kiraannya.';
  @override
  String get noMoneyData =>
      'Tambah belanja atau muat naik penyata dahulu, kemudian angka '
      'dipaparkan di sini.';
  @override
  String get searchTx => 'Cari Shopee, GrabFood, Maybank…';
  @override
  String txCount(int n, String inn, String out) =>
      '$n transaksi · masuk $inn · keluar $out';
  @override
  String get tapTxHint =>
      'Tekan satu untuk tukar kategori atau ketepikan daripada jumlah.';
  @override
  String get noMatches => 'Tiada yang sepadan.';
  @override
  String get category => 'Kategori';
  @override
  String get leaveOut => 'Ketepikan daripada jumlah';
  @override
  String get leaveOutHint =>
      'Contohnya memindahkan duit antara akaun anda sendiri.';
  @override
  String get leftOut => 'diketepikan';
  @override
  String get deleteTx => 'Padam transaksi';
  @override
  String get deleteTxAsk => 'Padam transaksi ini?';
  @override
  String get whatForHint => 'Nasi lemak, Grab, petrol…';
  @override
  String get date => 'Tarikh';
  @override
  String get amount => 'Jumlah';
  @override
  String get savedTx => 'Disimpan';

  // Upload statement
  @override
  String get uploadTitle => 'Muat naik penyata';
  @override
  String get whichBank => 'Bank atau e-dompet yang mana?';
  @override
  String get chooseStatement => 'Pilih penyata anda';
  @override
  String get chooseStatementHint =>
      'PDF dari perbankan dalam talian, atau fail CSV';
  @override
  String get statementPrivate =>
      'Penyata anda dibaca dalam telefon ini. Tiada apa-apa dihantar keluar.';
  @override
  String reading(String name) => 'Membaca $name…';
  @override
  String get pdfLocked =>
      'PDF ini berkunci. Masukkan kata laluannya (biasanya nombor IC atau '
      'tarikh lahir anda).';
  @override
  String get pdfWrongPassword => 'Kata laluan itu salah. Cuba lagi.';
  @override
  String get password => 'Kata laluan';
  @override
  String get unlock => 'Buka dan baca';
  @override
  String get passwordNotSaved =>
      'Kata laluan diguna sekali untuk membuka fail dan tidak disimpan.';
  @override
  String get pdfScanned =>
      'PDF ini nampak seperti gambar yang diimbas. Ambil gambar penyata itu '
      '(Guna gambar penyata), atau cuba fail CSV.';
  @override
  String get noRowsFound =>
      'Tiada transaksi dijumpai dalam fail ini. Cuba fail CSV dari bank anda.';
  @override
  String get wrongFileType => 'Sila pilih fail PDF atau CSV.';
  @override
  String get couldNotRead => 'Fail ini tidak dapat dibaca.';
  @override
  String foundRows(int n) => '$n transaksi dijumpai';
  @override
  String alreadyAdded(int n) => '$n sudah ditambah (tidak ditanda)';
  @override
  String get untickWrong => 'Buang tanda pada yang nampak salah.';
  @override
  String get already => 'sudah ditambah';
  @override
  String addRows(int n) => 'Tambah $n transaksi';
  @override
  String addedRows(int n) => '$n transaksi ditambah';
  @override
  String qrFromStatement(int made, int matched) =>
      '. QR gerai: $made baharu'
      '${matched > 0 ? ', $matched sudah ada (dikira sekali)' : ''}.';
  @override
  String get stallQrTag => 'QR gerai';
  @override
  String get sameQrTag => 'sama dengan bayaran QR yang sudah ada';
  @override
  String get stallLabel => 'Gerai';
  @override
  String get yourStatements => 'Penyata anda';
  @override
  String bankRange(int n, String from, String to) =>
      '$n transaksi · $from – $to';
  @override
  String get remove => 'Buang';
  @override
  String removeBankAsk(String bank) =>
      'Buang semua transaksi $bank yang dimuat naik?';

  // Money calendar
  @override
  String get greenDays => 'Hijau';
  @override
  String get orangeDays => 'Oren';
  @override
  String get redDays => 'Merah';
  @override
  String days(int n) => '$n hari';
  @override
  String greenMeans(String threshold) =>
      'Gaji atau pendapatan $threshold atau lebih masuk';
  @override
  String orangeMeans(String limit) => 'Biasa: belanja hingga $limit';
  @override
  String redMeans(String limit) => 'Belanja lebih daripada $limit';
  @override
  String limitIs(String limit, String how) => 'Had harian $limit = $how.';
  @override
  String get fixedNotCounted => 'Sewa dan bil tidak dikira dalam had ini.';
  @override
  String get moneyLegend => '+ duit masuk besar · • biasa · ! lebih had';
  @override
  String get change => 'Ubah';
  @override
  String get noTxDay => 'Tiada transaksi pada hari ini.';
  @override
  String get salaryDay => 'Duit masuk besar.';
  @override
  String overBy(String over, String spent, String limit) =>
      'Lebih had sebanyak $over = $spent − $limit.';
  @override
  String toSpare(String spare, String limit, String spent) =>
      'Dalam had, baki $spare = $limit − $spent.';
  @override
  String get noDailySpending => 'Tiada belanja harian.';
  @override
  String fixedLeftOut(String fixed) => ' Bil tetap $fixed tidak dikira.';
  @override
  String get close => 'Tutup';

  // Money settings
  @override
  String get moneySettings => 'Warna kalendar';
  @override
  String get moneySettingsHint =>
      'Had belanja harian dan hari duit masuk besar';
  @override
  String get ownLimit => 'Had belanja harian · merah jika lebih';
  @override
  String ownLimitHint(String now, String how) =>
      'Sekarang $now = $how. Biarkan kosong untuk kiraan automatik.';
  @override
  String get salaryThreshold => 'Hijau apabila pendapatan sekurang-kurangnya';

  // Calendar
  @override
  String get calendarStall => 'Gerai';
  @override
  String get calendarMoney => 'Duit';
  @override
  String get calendarEmptyHint =>
      'Malam berniaga dan belanja anda dipaparkan di sini ikut hari.';
  @override
  String get calendarStallEmpty =>
      'Malam untung dan rugi anda dipaparkan di sini selepas anda mula '
      'berniaga.';
  @override
  String get calendarLegend =>
      '+ untung · − rugi · × hari rehat · • hari jadual';
  @override
  String get sellingDay => 'Hari jadual';
  @override
  String get tapADay => 'Tekan satu hari untuk lihat di sini.';
  @override
  String get colourMeaning => 'Maksud setiap warna';
  @override
  String get prevMonth => 'Bulan sebelum';
  @override
  String get nextMonth => 'Bulan seterusnya';
  @override
  String get monthConclusion => 'Rumusan bulan';
  @override
  String get stallMadeMoney => 'Gerai anda untung bulan ini';
  @override
  String get stallLostMoney => 'Gerai anda rugi bulan ini';
  @override
  String get stallBrokeEven => 'Gerai anda balik modal bulan ini';
  @override
  String get profitLabel => 'Untung';
  @override
  String get perNight => 'Setiap malam';
  @override
  String get fullBreakdown => 'Pecahan penuh';
  @override
  String get soldItems => 'Terjual';
  @override
  String get avgPrice => 'Purata harga';
  @override
  String get costEach => 'Kos setiap satu';
  @override
  String get profitEach => 'Untung setiap satu';
  @override
  String eachItem(int sold, String price, String cost, String profit) =>
      '$sold terjual. Setiap satu: harga $price, kos $cost, untung $profit';
  @override
  String get bestNight => 'Malam terbaik';
  @override
  String get worstNight => 'Malam paling teruk';
  @override
  String get beforeYourTime =>
      'Untung ini belum tolak upah untuk masa anda sendiri.';
  @override
  String get noNightsInMonth => 'Tiada malam berniaga bulan ini.';

  // Me
  @override
  String get meTitle => 'Saya';
  @override
  String get meEmptyHint => 'Nama dan butiran gerai anda dipaparkan di sini.';
  @override
  String get editStall => 'Butiran gerai';

  // + sheet
  @override
  String get addTitle => 'Anda mahu tambah apa?';
  @override
  String get addDoneTonight => 'Selesai malam ini';
  @override
  String get addQrPayment => 'Tambah bayaran QR';
  @override
  String get addBoughtStock => 'Beli stok';
  @override
  String get addSpending => 'Tambah belanja';
  @override
  String get addRead => 'Baca penyata atau tangkapan skrin TNG';
  @override
  String get addStatement => 'Muat naik penyata';
  @override
  String get addSplitBill => 'Bahagi bil';
  @override
  String get loadError =>
      'Rekod anda tidak dapat dibaca. Tutup aplikasi dan buka semula.';
  @override
  String get comingSoon => 'Belum siap: akan datang dalam kemas kini nanti.';
  @override
  String get setUpFirst => 'Sediakan gerai anda dahulu, di tab Gerai.';

  // Split bill
  @override
  String get me => 'Saya';
  @override
  String get splitTitle => 'Bahagi bil';
  @override
  String get splitNew => 'Bahagi bil baharu';
  @override
  String get trySampleReceipt => 'Cuba resit contoh';
  @override
  String get sampleReceipt => 'Resit contoh';
  @override
  String get billTitleLabel => 'Bil untuk apa?';
  @override
  String get billTitleHint => 'Nama kedai, contohnya Restoran Ali';
  @override
  String get splitStart => 'Ada resit?';
  @override
  String get splitStartHelp =>
      'Ambil gambar. Aplikasi baca item dan harga pada telefon ini.';
  @override
  String get typeItems => 'Tiada resit: taip item';
  @override
  String get tapWhatYouHad => 'Tekan apa yang anda makan';
  @override
  String tapWhatHad(String name) => 'Tekan apa yang $name makan';
  @override
  String get tapHelp =>
      'Dua orang boleh tekan item yang sama. Aplikasi bahagi harganya.';
  @override
  String get nobodyYet => 'Belum ada sesiapa';
  @override
  String itemsLeft(int n) => '$n item lagi';
  @override
  String get seeShares => 'Lihat bahagian';
  @override
  String allTaken(int n) =>
      'Semua $n sudah diambil. Buang satu dahulu, atau pilih "$everyone" '
      'kalau dikongsi.';
  @override
  String get everyone => 'Semua orang';
  @override
  String get tapWhatShared => 'Tekan apa yang semua orang kongsi';
  @override
  String get billKept =>
      'Belum siap. Bil ini disimpan sehingga anda tutup aplikasi.';
  @override
  String continueBill(String title) => 'Sambung: $title';
  @override
  String get whoPaysWhat => 'Siapa bayar berapa';
  @override
  String get youPaid => 'Anda bayar';
  @override
  String get youPaidTheBill => 'Anda yang bayar bil';
  @override
  String get paysYou => 'Bayar kepada anda';
  @override
  String stillOwedToYou(String amount) =>
      '$amount masih belum dibayar kepada anda';
  @override
  String get total => 'Jumlah';
  @override
  String get quickAskHelp => 'Harga minuman atau hidangan yang dikongsi.';
  @override
  String get addFriend => 'Tambah kawan';
  @override
  String get friendName => 'Nama';
  @override
  String get rename => 'Tukar nama';
  @override
  String get addItem => 'Tambah item';
  @override
  String get editItem => 'Ubah item';
  @override
  String get itemName => 'Item';
  @override
  String get itemPrice => 'Harga satu';
  @override
  String get itemQty => 'Berapa banyak';
  @override
  String get removeItem => 'Buang item';
  @override
  String get untapOne => 'Tolak satu';
  @override
  String unitsLeft(int n) => n == 0 ? 'semua sudah diambil' : 'tinggal $n';
  @override
  String sharedBy(int n) => 'dikongsi $n orang';
  @override
  String get shareItem => 'Kami kongsi ini';
  @override
  String get changeSharers => 'Ubah siapa yang kongsi';
  @override
  String whoShared(String item) => 'Siapa kongsi $item?';
  @override
  String get tickWhoShared => 'Tandakan sekurang-kurangnya seorang.';
  @override
  String equalShare(String total, int n, String each) =>
      '$total ÷ $n orang = $each seorang';
  @override
  String amountRange(String low, String high) => '$low hingga $high';
  @override
  String get chargesAfter => 'Caj perkhidmatan dan SST ditambah selepas ini.';
  @override
  String onlyOneShares(String name, String item) =>
      'Hanya 1 orang untuk $item ($name), jadi orang itu bayar semuanya.';
  @override
  String get quickSplit => 'Bahagi satu minuman atau hidangan';
  @override
  String get quickName => 'Apa yang dikongsi? (tidak wajib)';
  @override
  String get quickItem => 'Minuman kongsi';
  @override
  String get whoSharedIt => 'Siapa yang kongsi?';
  @override
  String get quickNeeds => 'Tandakan siapa yang kongsi, atau tambah kawan.';
  @override
  String get chargesTitle => 'Caj perkhidmatan dan SST';
  @override
  String get chargesAmounts => 'Jumlah pada resit';
  @override
  String get chargesRates => 'Kadar';
  @override
  String get serviceAmount => 'Caj perkhidmatan (RM)';
  @override
  String get sstAmount => 'SST (RM)';
  @override
  String get serviceRate => 'Caj perkhidmatan %';
  @override
  String get sstRate => 'SST %';
  @override
  String get receiptTotal => 'Jumlah yang tercetak pada resit';
  @override
  String get chargesHowAmounts =>
      'Dibahagi ikut banyak mana setiap orang makan.';
  @override
  String get chargesHowRates =>
      'Caj perkhidmatan dan SST dikira atas harga makanan sahaja.';
  @override
  String get rateHint => 'Taip kadar seperti 6 atau 10';
  @override
  String get whoPaid => 'Siapa yang bayar bil?';
  @override
  String receiptMatches(String total) => 'Jumlah resit $total sama dengan bil.';
  @override
  String receiptDiffers(String printed, String bill) =>
      'Jumlah resit $printed, kiraan bil $bill. '
      'Semak harga, caj perkhidmatan dan SST.';
  @override
  String get paidTheBill => 'Yang bayar bil';
  @override
  String pays(String name) => 'Bayar kepada $name';
  @override
  String get roundingNote =>
      'Pembundaran tidak merugikan orang yang bayar: paling banyak lebih '
      'RM0.01.';
  @override
  String get saveBill => 'Simpan bil';
  @override
  String get startOver => 'Mula semula';
  @override
  String get billSaved => 'Bil disimpan';
  @override
  String paidBack(int paid, int n) => '$paid daripada $n sudah bayar balik';
  @override
  String stillOwedTo(String amount, String name) =>
      '$amount masih belum dibayar kepada $name';
  @override
  String get allSettled => 'Semua sudah selesai';
  @override
  String whatTheyHad(String name) => 'Kiraan untuk $name';
  @override
  String sendTo(String name) => 'Hantar kepada $name';
  @override
  String get sendToGroup => 'Hantar ke kumpulan';
  @override
  String get copySummary => 'Salin ringkasan';
  @override
  String get copied => 'Disalin';
  @override
  String get noWhatsApp => 'WhatsApp tidak dapat dibuka. Mesej sudah disalin.';
  @override
  String get markPaid => 'Tanda sudah bayar';
  @override
  String get paid => 'Sudah bayar';
  @override
  String get deleteBill => 'Padam bil';
  @override
  String get deleteBillAsk => 'Padam bil ini? Ia tidak boleh dikembalikan.';
  @override
  String ownShare(String amount) => 'Bahagian sendiri $amount';
  @override
  String get whatYouHad => 'Apa yang anda makan';
  @override
  String get yourBills => 'Bil anda';
  @override
  String get noBills =>
      'Belum ada bil disimpan. Bahagi satu bil dan simpan, dan ia dipaparkan '
      'di sini.';
  @override
  String get searchBills => 'Cari kedai atau nama kawan';
  @override
  String get filterAll => 'Semua';
  @override
  String get filterOwed => 'Belum selesai';
  @override
  String get filterPaid => 'Sudah selesai';
  @override
  String get noBillsMatch => 'Tiada bil yang sepadan.';
  @override
  String get friendsOweYou => 'Kawan hutang anda';
  @override
  String get youOwe => 'Anda hutang';
  @override
  String acrossPeople(int n) => 'dari $n bahagian yang belum dibayar';
  @override
  String acrossBills(int n) => 'pada $n bil';
  @override
  String billLine(String date, String paidBy, int n) =>
      '$date · $paidBy · $n orang';
  @override
  String get allPaidPill => 'Semua sudah bayar';
  @override
  String paidPill(int paid, int n) => '$paid/$n sudah bayar';

  // App lock (step 6)
  @override
  String get appLock => 'Kunci aplikasi';
  @override
  String get appLockHint => 'Minta PIN apabila aplikasi dibuka';
  @override
  String get lockWhy =>
      'Minta PIN apabila aplikasi dibuka atau dibuka semula selepas 2 minit, '
      'supaya orang lain yang guna telefon anda tidak nampak duit anda.';
  @override
  String get setPin => 'Tetapkan PIN';
  @override
  String get changePin => 'Tukar PIN';
  @override
  String get turnOffLock => 'Matikan kunci';
  @override
  String get lockOn => 'Kunci dihidupkan.';
  @override
  String get useFingerprint => 'Buka dengan cap jari juga';
  @override
  String get fingerprintHint => 'PIN masih boleh diguna.';
  @override
  String get noFingerprint =>
      'Telefon ini belum ada cap jari, jadi hanya PIN boleh membukanya.';
  @override
  String get choosePin => 'Pilih PIN, 4 hingga 6 nombor';
  @override
  String get repeatPin => 'Taip PIN yang sama sekali lagi';
  @override
  String get pinsDiffer => 'Kedua-dua PIN tidak sama. Mula semula.';
  @override
  String get pinLength => 'PIN mesti 4 hingga 6 nombor.';
  @override
  String get pinSaved => 'PIN disimpan. Aplikasi kini akan memintanya.';
  @override
  String get lockOff => 'Kunci dimatikan.';
  @override
  String get enterPin => 'Masukkan PIN anda';
  @override
  String get enterOldPin => 'Masukkan PIN anda dahulu';
  @override
  String get wrongPin => 'PIN salah.';
  @override
  String waitToTry(int seconds) =>
      'Terlalu banyak cubaan salah. Cuba lagi dalam $seconds saat.';
  @override
  String get unlockReason => 'Buka Share2 Money';
  @override
  String get unlockFingerprint => 'Guna cap jari';
  @override
  String get forgotPinTitle => 'Lupa PIN anda?';
  @override
  String get forgotPin =>
      'Tiada jalan lain, supaya duit anda kekal peribadi. Kosongkan storan '
      'aplikasi ini di Tetapan telefon anda, kemudian pulihkan sandaran '
      'terkini anda.';
  @override
  String get ok => 'OK';

  // Backup and export (step 6)
  @override
  String get backupTitle => 'Sandaran dan eksport';
  @override
  String get backupHint => 'Simpan salinan rekod anda di luar telefon ini';
  @override
  String get backupWhy =>
      'Rekod anda hanya ada dalam telefon ini. Fail sandaran menyimpan '
      'semuanya: malam berniaga, bayaran QR, duit dan bil yang dibahagi. '
      'Simpan di Google Drive atau hantar kepada diri sendiri, supaya rekod '
      'tidak hilang jika telefon hilang.';
  @override
  String get makeBackup => 'Buat sandaran';
  @override
  String get restoreBackup => 'Pulihkan dari sandaran';
  @override
  String lastBackup(String when) => 'Sandaran terakhir: $when';
  @override
  String get noBackupYet => 'Belum ada sandaran.';
  @override
  String backupDue(int nights) =>
      '$nights malam hanya ada di telefon ini. Tekan untuk buat sandaran.';
  @override
  String get backupSaved => 'Sandaran disimpan.';
  @override
  String get exportCsv => 'Eksport untuk Excel (CSV)';
  @override
  String get exportTxs => 'Transaksi';
  @override
  String get exportNights => 'Malam berniaga';
  @override
  String get exportSaved => 'Disimpan.';
  @override
  String get saveFailed => 'Fail tidak dapat disimpan. Cuba lagi.';
  @override
  String restoreAsk(String made, int txs, int nights, int bills) =>
      'Pulihkan sandaran yang dibuat pada $made? Ia ada $txs transaksi, '
      '$nights malam berniaga dan $bills bil. Semua yang ada dalam aplikasi '
      'sekarang akan diganti.';
  @override
  String get restore => 'Pulihkan';
  @override
  String get restored => 'Sandaran dipulihkan.';
  @override
  String get notBackup => 'Fail itu bukan sandaran Share2 Money.';
  @override
  String get backupTooNew =>
      'Sandaran itu dibuat oleh versi aplikasi yang lebih baharu. Kemas kini '
      'aplikasi dahulu.';
  @override
  String get backupDamaged =>
      'Fail sandaran itu rosak, jadi tiada apa-apa yang diubah.';

  // My QR picture, theme, your data
  @override
  String get myQr => 'Tunjuk QR saya';
  @override
  String get myQrHint => 'QR DuitNow / TNG anda, untuk diimbas pelanggan';
  @override
  String get myQrTitle => 'QR saya';
  @override
  String get scanToPay => 'Imbas untuk bayar dengan DuitNow atau Touch \'n Go';
  @override
  String get noQrYet => 'Belum ada gambar QR';
  @override
  String get noQrHint =>
      'Tambah gambar QR DuitNow atau TNG anda, dari galeri atau tangkapan '
      'skrin. Kemudian tunjukkan kepada pelanggan dari sini.';
  @override
  String get addQrPicture => 'Tambah gambar QR';
  @override
  String get changeQrPicture => 'Tukar gambar';
  @override
  String get removeQrPicture => 'Buang gambar';
  @override
  String get removeQrAsk => 'Buang gambar QR anda dari aplikasi?';
  @override
  String get qrSaved => 'Gambar QR disimpan.';
  @override
  String get qrRemoved => 'Gambar QR dibuang.';
  @override
  String get notAPicture => 'Aplikasi tidak dapat membaca fail itu.';
  @override
  String get pictureBroken =>
      'Gambar ini tidak dapat dipaparkan. Tambah sekali lagi.';
  @override
  String get qrCheckNote =>
      'Semak sekali: imbas dengan telefon lain sebelum malam pertama anda.';

  @override
  String get themeTitle => 'Tema';
  @override
  String get themeSystem => 'Sama seperti telefon';
  @override
  String get themeLight => 'Cerah';
  @override
  String get themeDark => 'Gelap';

  @override
  String get yourData => 'Data anda';
  @override
  String get yourDataHint => 'Di mana rekod anda, dan cara padam semua';
  // Usage counts: asked once on first open, then a switch in Me.
  @override
  String get usageAsk => 'Boleh kami kira cara aplikasi ini diguna?';
  @override
  String get usageWhat =>
      'Ini bantu kami tahu skrin mana yang susah diguna. Kami hanya kira '
      'bahawa sesuatu berlaku, seperti "mula berniaga" atau "bil disimpan". '
      'Kiraan itu dihantar ke Google Firebase dengan ID rawak, model telefon '
      'anda dan anggaran kawasan anda.';
  @override
  String get usageNever =>
      'Tidak pernah dihantar: jumlah RM, untung atau rugi, nama, tempat anda '
      'atau gambar.';
  @override
  String get usageYes => 'Boleh';
  @override
  String get usageNo => 'Tidak';
  @override
  String get usageLater =>
      'Aplikasi berfungsi sama sahaja. Ubah pilihan ini bila-bila masa di '
      'Saya.';
  @override
  String get usageSwitch => 'Kira cara aplikasi diguna';
  @override
  String get usageSwitchHint =>
      'Kiraan sahaja. Tidak sekali-kali RM, nama atau gambar.';
  @override
  List<String> get dataFacts => const [
    // PLACEHOLDER: keep in step with strings_en.dart.
    'Rekod anda kekal dalam telefon ini. Aplikasi ini tiada akaun dan tidak '
        'menghantar rekod anda ke mana-mana.',
    'Penyata dan gambar dibaca dalam telefon ini.',
    'Sandaran hanya disimpan di tempat yang anda pilih.',
    'Jika aplikasi dibuang, semua rekod dalam telefon ini terpadam.',
  ];
  @override
  String get privacyPolicy => 'Dasar privasi';
  @override
  String get deleteAll => 'Padam semua rekod';
  @override
  String get deleteAllWhy =>
      'Memadam semua malam berniaga, bayaran QR, transaksi, bil yang dibahagi '
      'dan butiran gerai anda dari telefon ini. Kunci aplikasi kekal. Buat '
      'sandaran dahulu jika anda mungkin mahukannya semula.';
  @override
  String get deleteAllAsk =>
      'Padam semua rekod dalam telefon ini? Ia tidak boleh dikembalikan.';
  @override
  String get deleteEverything => 'Padam semuanya';
  @override
  String get allDeleted => 'Semua rekod sudah dipadam.';

  // Reading photos on the phone
  @override
  String get readingPhoto => 'Membaca gambar…';
  @override
  String get photoFailed =>
      'Gambar itu tidak dapat dibaca. Cuba lagi, atau taip sendiri.';
  @override
  String get scanReceipt => 'Imbas resit';
  @override
  String get receiptFromGallery => 'Pilih gambar resit';
  @override
  String get noItemsFound =>
      'Tiada item dijumpai dalam gambar itu. Cuba lagi dengan seluruh resit '
      'rata dan cahaya terang, atau taip item itu.';
  @override
  String get scannedTitle => 'Dibaca dari gambar anda';
  @override
  String get scannedCheck =>
      'Semak setiap item dan harga dengan resit. Tekan item untuk betulkan, '
      'atau tambah yang tertinggal.';
  @override
  String itemsVsSubtotal(String items, String sub) =>
      'Jumlah item ialah $items, tetapi jumlah kecil pada resit ialah $sub: '
      'mungkin ada item yang tertinggal atau salah baca.';
  @override
  String roundingLeftOut(String r, String total) =>
      'Pembundaran pada resit ($r) tidak dikira, jadi bil ialah $total.';
  @override
  String notReadRows(int n) => 'Tidak dibaca sebagai item ($n)';

  // TNG screenshots
  @override
  String get addScreenshots => 'Tambah tangkapan skrin TNG';
  @override
  String get screenshotsTitle => 'Tangkapan skrin TNG';
  @override
  String get screenshotsWhy =>
      'Ambil tangkapan skrin sejarah transaksi Touch \'n Go eWallet anda, '
      'dengan tarikhnya kelihatan, kemudian pilih di sini. Aplikasi '
      'membacanya dalam telefon ini dan tunjuk apa yang dijumpai sebelum '
      'menambah apa-apa.';
  @override
  String get pickScreenshots => 'Pilih tangkapan skrin';
  @override
  String get pickMoreScreenshots => 'Pilih tangkapan skrin lagi';
  @override
  String get noPaymentsFound =>
      'Tiada bayaran dijumpai. Pilih tangkapan skrin halaman sejarah '
      'transaksi, dengan tarikhnya kelihatan.';
  @override
  String foundPayments(int n) => '$n bayaran dijumpai';
  @override
  String alreadyHaveQr(int n) =>
      '$n nampak seperti bayaran yang sudah ada (tidak ditanda)';
  @override
  String leftOutPayments(int n) =>
      '$n tidak dimasukkan: gagal, dibatalkan, atau tiada tarikh pada '
      'tangkapan skrin';
  @override
  String get foundCheck =>
      'Buang tanda pada yang nampak salah. Anda tentukan perniagaan atau '
      'peribadi di skrin Bayaran QR.';
  @override
  String get looksBusiness => 'nampak seperti perniagaan';
  @override
  String get looksPersonal => 'nampak seperti peribadi';
  @override
  String get notSure => 'tidak pasti';
  @override
  String addPayments(int n) => 'Tambah $n bayaran';
  @override
  String addedQr(int n) => '$n bayaran QR ditambah. Semak di bawah Bayaran QR.';

  @override
  String get renameOrRemove => 'tukar nama atau buang';
  @override
  String get holdToRename => 'Tekan lama pada nama untuk tukar atau buang.';

  // Statement photos
  @override
  String get statementPhoto => 'Guna gambar penyata';
  @override
  String get takePhoto => 'Ambil gambar';
  @override
  String get fromGallery => 'Pilih dari galeri';
  @override
  String get noRowsInPhoto =>
      'Tiada transaksi dijumpai dalam gambar itu. Ambil gambar dengan kertas '
      'rata, cahaya terang, dan tarikh serta jumlah kelihatan.';

  // Money words
  @override
  String get untung => 'Untung';
  @override
  String get rugi => 'Rugi';

  // Language
  @override
  String get languageTitle => 'Bahasa';

  // Dates (intl patterns) and calendar heads, Monday first
  @override
  String get dayPattern => 'EEE d MMM';
  @override
  String get dayYearPattern => 'EEE d MMM yyyy';
  @override
  String get shortDayPattern => 'd MMM';
  @override
  String get monthPattern => 'MMMM yyyy';
  @override
  String get timePattern => 'h:mm a';
  @override
  List<String> get weekdayHeads => const ['I', 'S', 'R', 'K', 'J', 'S', 'A'];

  // Stall working
  @override
  String cashWorking(
    String sales,
    String end,
    String start,
    String supplies,
    String taken, {
    String? fee,
  }) =>
      'Jualan tunai $sales = duit akhir $end − duit pecahan $start '
      '+ dibayar dari kotak $supplies + diambil untuk diri sendiri $taken'
      '${fee == null ? '' : ' + sewa tapak dari kotak $fee'}';
  @override
  String get notPackedUp => 'Gerai belum ditutup';
  @override
  String stockWorking(String name, String cost, int nights) =>
      nights == 1 ? '$name: $cost' : '$name: $cost ÷ $nights malam';
  @override
  String stallWorking(String result, String sales, String costs) =>
      '$result = jualan $sales − kos $costs';
  @override
  String nightWorking(String result, String cash, String qr, String costs) =>
      '$result = tunai $cash + QR $qr − kos $costs';
  @override
  String costsWorking(
    String costs,
    String fees,
    String supplies,
    String qrOut,
    String stock, {
    String? goods,
  }) =>
      'Kos $costs = sewa tapak $fees + dibayar dari kotak $supplies '
      '+ dibayar melalui QR $qrOut + stok $stock'
      '${goods == null ? '' : ' + modal barang $goods'}';
  @override
  String eachNightWorking(int sold) =>
      'Setiap satu = jumlah malam ÷ $sold terjual';
  @override
  String eachMonthWorking(int sold) =>
      'Setiap satu = jumlah bulan ÷ $sold terjual';
  @override
  String monthWorking(String sales, String costs) =>
      '= jualan $sales − kos $costs';
  @override
  String perNightWorking(String profit, int nights, int up, int down) =>
      '= $profit ÷ $nights malam ($up untung, $down rugi)';
  @override
  String spotWorking(String profit, int nights) => '$profit ÷ $nights malam';
  @override
  String trendWorking(int percent, String how) => percent == 0
      ? 'Jualan lebih kurang sama dengan 4 minggu sebelumnya: $how'
      : 'Jualan ${percent > 0 ? 'naik' : 'turun'} ${percent.abs()}% '
            'berbanding 4 minggu sebelumnya: $how';
  @override
  String dateAtPlaces(String date, String places) => '$date di $places';

  // Money working
  @override
  String get ownLimitHow => 'had harian anda sendiri';
  @override
  String autoLimitHow(String income, String fixed) =>
      '70% × (purata pendapatan $income − bil tetap $fixed) ÷ 30 hari';
  @override
  String startLimitHow(String limit) =>
      'had permulaan $limit (tambah pendapatan anda untuk sesuaikannya)';
  @override
  String autoLimit(String limit, String how) => 'Automatik: $limit = $how.';
  @override
  String spendingWorking(int percent, int days, String how) {
    final word = percent > 0
        ? 'naik $percent% berbanding'
        : percent < 0
        ? 'turun ${-percent}% berbanding'
        : 'sama dengan';
    return 'Belanja $word hari 1 hingga $days bulan lepas: $how';
  }

  @override
  String inAmount(String amount) => 'masuk $amount';
  @override
  String outAmount(String amount) => 'keluar $amount';
  @override
  String spentAmount(String amount) => 'belanja $amount';

  // The numbers
  @override
  String get savingsRate => 'Kadar simpanan';
  @override
  String keptWorking(int rate, String net, String income) =>
      'Anda simpan $rate% daripada pendapatan: bersih $net ÷ pendapatan '
      '$income.';
  @override
  String overspentWorking(int rate, String net, String income) =>
      'Anda belanja lebih daripada duit masuk: bersih $net ÷ pendapatan '
      '$income = −$rate%.';
  @override
  String get weekendVsWeekday => 'Hujung minggu dan hari biasa';
  @override
  String weekendWorking({
    required String weekendAverage,
    required String weekend,
    required int weekendDays,
    required String weekdayAverage,
    required String weekday,
    required int weekdayDays,
    required String times,
  }) =>
      'Hujung minggu anda belanja $weekendAverage sehari ($weekend ÷ '
      '$weekendDays hari), berbanding $weekdayAverage pada hari biasa '
      '($weekday ÷ $weekdayDays hari): $times×.';
  @override
  String get fixedCommitments => 'Komitmen tetap';
  @override
  String fixedWorking(String fixed, int percent, String rest, String spent) =>
      'Sewa dan bil $fixed, iaitu $percent% daripada belanja. '
      'Belanja harian $rest = $spent − $fixed.';
  @override
  String get overLimitDays => 'Hari lebih had';
  @override
  String overLimitWorking(int n, String limit) =>
      '$n hari merah bulan ini, setiap satu lebih daripada had harian $limit.';
  @override
  String get regularPayments => 'Bayaran tetap';
  @override
  String regularWorking(String names) =>
      'Bayaran ini keluar dalam dua bulan atau lebih: $names.';

  @override
  String categoryName(Category c) => switch (c) {
    Category.income => 'Pendapatan',
    Category.topUp => 'Tambah nilai',
    Category.food => 'Makan & minum',
    Category.groceries => 'Barang dapur',
    Category.transport => 'Pengangkutan',
    Category.shopping => 'Beli-belah',
    Category.bills => 'Bil',
    Category.rent => 'Sewa & rumah',
    Category.fun => 'Hiburan & langganan',
    Category.transfers => 'Pindahan wang',
    Category.others => 'Lain-lain',
  };
  @override
  String get otherBank => 'Lain-lain';

  // Why a payment was guessed business or personal
  @override
  String get guessSmallQr => 'Bayaran QR kecil, nampak seperti pelanggan';
  @override
  String get guessBigTransfer =>
      'Pindahan masuk yang besar, mungkin keluarga atau simpanan, bukan jualan';
  @override
  String get guessReload => 'Tambah nilai atau bayaran balik, bukan jualan';
  @override
  String get guessReceived => 'Duit diterima, mungkin pelanggan';
  @override
  String get guessSupplies => 'Nampak seperti stok atau bekalan untuk gerai';
  @override
  String get guessPersonal => 'Nampak seperti belanja peribadi';
  @override
  String get guessNotSure => 'Tidak pasti, sila tentukan';
  @override
  String get paymentReceived => 'Bayaran diterima';
  @override
  String get payment => 'Bayaran';

  // Split bill working and messages
  @override
  String billWorking(String bill, String food, String? service, String? sst) =>
      'Bil $bill = makanan $food'
      '${service == null ? '' : ' + caj perkhidmatan $service'}'
      '${sst == null ? '' : ' + SST $sst'}';
  @override
  String get serviceCharge => 'Caj perkhidmatan';
  @override
  String sharedWorking(String name, String each, String total, int people) =>
      '$name ($each$total kongsi ÷ $people)';
  @override
  String chargeEqualWorking(String charge, String total, int people) =>
      '$charge: $total ÷ $people orang';
  @override
  String chargeWorking(String charge, String mine, String food, String total) =>
      '$charge: $mine ÷ makanan $food × $total';
  @override
  String get rounding => 'Pembundaran';
  @override
  String get roundingPayer => 'Pembundaran (yang bayar tidak rugi)';
  @override
  String get untitledBill => 'Bil';
  @override
  String namePaid(String name) => '$name bayar';
  @override
  String messageHello(String name, String bill, String date) =>
      'Hai $name! Bahagian anda untuk $bill ($date):';
  @override
  String messageTotal(String amount) => 'Jumlah: $amount';
  @override
  String messagePay(String payer) => 'Sila bayar kepada $payer. Terima kasih!';
  @override
  String messagePayBack(String payer) =>
      '$payer sudah bayar. Sila bayar balik:';
  @override
  String get messagePaid => 'sudah bayar';
  @override
  String get messageEnd => '— dibahagi dengan Share2 Money';
  @override
  String get meAsPayee => 'saya';
  @override
  String get meAsPayer => 'Saya';
  @override
  String get subtotal => 'Jumlah kecil';
  @override
  String get receiptTotalLine => 'JUMLAH';

  // PIN pad, for screen readers
  @override
  String pinTyped(int n) => '$n daripada 6';

  // Sample stall
  @override
  String get sampleStallName => 'Matcha Mood (contoh)';
  @override
  String get samplePowder => 'Serbuk matcha 1kg';
  @override
  String get sampleMilk => 'Susu segar 10L';
  @override
  String get sampleCups => 'Cawan dan penutup (500)';

  // CSV export
  @override
  List<String> get csvTxHeader => const [
    'Tarikh',
    'Butiran',
    'Duit masuk (RM)',
    'Duit keluar (RM)',
    'Kategori',
    'Bank',
    'Dikira dalam jumlah',
  ];
  @override
  List<String> get csvNightHeader => const [
    'Malam',
    'Tempat',
    'Terjual',
    'Jualan tunai (RM)',
    'QR masuk (RM)',
    'Sewa tapak (RM)',
    'Bekalan dibayar tunai (RM)',
    'Modal barang (RM)',
    'Dibayar melalui QR (RM)',
    'Stok diguna (RM)',
    'Kos (RM)',
    'Untung (RM)',
    'Tidak berniaga',
  ];
  @override
  String get csvYes => 'Ya';
  @override
  String get csvNo => 'Tidak';
  @override
  String get csvNoStall => 'Tidak (gerai)';

  // Fixes from the 23 Dec test
  @override
  String get qrAskAll => 'Duit QR malam ini, semua gerai?';
  @override
  String get qrAskAllHelp =>
      'Taip jumlah untuk semua gerai anda malam ini, bukan gerai ini sahaja. '
      'Jumlah ini dibahagi antara gerai mengikut jualan tunai, jadi bahagian '
      'gerai ini boleh berubah sehingga gerai terakhir ditutup.';
  @override
  String get cashBelowZeroTitle => 'Sila semak duit tunai';
  @override
  String cashBelowZero(String working) =>
      '$working.\n\nJualan tunai tidak boleh kurang daripada sifar. Semak duit '
      'dalam kotak, duit pecahan, dan apa yang dibayar dari kotak.';
  @override
  String get checkAgain => 'Semak semula';
  @override
  String get changeStart => 'Tukar duit pecahan';
  @override
  String get leavePackUpAsk =>
      'Keluar dari tutup gerai? Belum ada yang disimpan. Gerai ini kekal '
      'dibuka sehingga anda tutup.';
  @override
  String get leave => 'Keluar';
  @override
  String get keepPackingUp => 'Teruskan tutup gerai';
  @override
  String get addThisNight => 'Tambah malam tersebut';
  @override
  String get needPlaceName => 'Beri nama tempat ini';

  @override
  String get tngTitle => 'Kira fi TNG';
  @override
  String get tngHint => 'Duit QR peniaga TNG dan fi 0.5%';
  @override
  String tngThisMonth(String sum, String limit) =>
      'TNG bulan ini: $sum daripada $limit';
  @override
  String get tngAsk => 'Berapa daripadanya QR peniaga TNG?';
  @override
  String get tngNone => 'Tiada';
  @override
  String get tngAll => 'Semua';
  @override
  String get tngPart => 'Sebahagian';
  @override
  String tngPartOf(String sum) => 'Sebahagian: $sum';
  @override
  String get tngPartAsk => 'Berapa duit TNG?';
  @override
  String get tngPartHelp =>
      'Hanya duit yang dibayar ke QR peniaga TNG anda. Jangan masukkan QR bank dan QR peribadi.';
  @override
  String tngTooMuch(String sum) =>
      'Bahagian TNG ($sum) tidak boleh lebih daripada semua duit QR.';
  @override
  String get tngCollected => 'Melalui QR peniaga TNG anda';
  @override
  String tngOfLimit(String limit) => 'daripada $limit';
  @override
  String tngLeft(String left, String limit) =>
      '$left lagi sebelum sampai $limit. Setakat itu, semua fi dipulangkan.';
  @override
  String tngOver(String limit) =>
      'Lebih daripada $limit, jadi fi tidak dipulangkan. Fi dikira atas seluruh bulan, termasuk $limit yang pertama.';
  @override
  String get tngNoFeeYet =>
      'Tiada fi untuk bulan ini. Ia bermula 1 Januari 2027.';
  @override
  String get tngFee => 'Fi yang TNG ambil';
  @override
  String tngRefund(String day) => 'Dipulangkan sebelum atau pada $day';
  @override
  String get tngCost => 'Anda bayar';
  @override
  String tngNotMarked(int n, String sum) =>
      '$n malam dengan duit QR $sum belum ditanda TNG atau bukan, jadi tidak dikira di sini. Buka malam itu, tekan gerai dan pilih.';
  @override
  String get tngNotes =>
      'Ini anggaran daripada nombor yang anda taip. TNG membundarkan fi bagi setiap bayaran, jadi nombornya boleh berbeza beberapa sen. Fi ini tidak ditolak daripada untung dalam aplikasi ini. Duit yang dibayar ke QR bank tidak dikira di sini.';

  // Saving online (web version)
  @override
  String get onlineTitle => 'Simpan dalam talian';
  @override
  String get savesByItself =>
      'Setiap perubahan disimpan dalam talian secara automatik';
  @override
  String get onlineWhy =>
      'Rekod anda hanya ada dalam pelayar ini. Jika ia dikosongkan, rekod hilang. Dengan akaun, setiap perubahan turut disimpan dalam talian secara automatik, dan anda boleh buka rekod di telefon atau komputer lain.';
  @override
  String get onlineCard =>
      'Rekod anda hanya ada dalam pelayar ini. Tekan untuk simpan dalam talian.';
  @override
  String get onlineChooseCard =>
      'Rekod di sini berbeza daripada salinan dalam talian. Tekan untuk pilih.';
  @override
  String get onlineSignInCard =>
      'Perubahan baharu tidak disimpan dalam talian. Tekan untuk log masuk semula.';
  @override
  String get makeAccount => 'Buat akaun';
  @override
  String get haveAccount => 'Saya sudah ada akaun';
  @override
  String get signIn => 'Log masuk';
  @override
  String get accountName => 'Nama akaun';
  @override
  String get accountNameHelp =>
      'Nombor telefon anda, atau apa-apa nama yang mudah diingat';
  @override
  String get accountNameShort => 'Sekurang-kurangnya 3 huruf atau nombor';
  @override
  String get newPassword => 'Kata laluan baharu';
  @override
  String get passwordShort => 'Sekurang-kurangnya 8 huruf atau nombor';
  @override
  String get showPassword => 'Tunjuk kata laluan';
  @override
  String get forgotPassword => 'Lupa kata laluan?';
  @override
  String get recoveryCode => 'Kod pemulihan';
  @override
  String get recoveryCodeHelp => '16 huruf dan nombor yang anda catat';
  @override
  String get setNewPassword => 'Tetapkan kata laluan baharu';
  @override
  String get writeCodeDown => 'Catat kod ini';
  @override
  String get writeCodeWhy =>
      'Ini satu-satunya cara untuk masuk semula jika anda lupa kata laluan. Ia ditunjukkan sekali sahaja, dan tiada sesiapa boleh mencarinya untuk anda.';
  @override
  String get copyCode => 'Salin kod';
  @override
  String get codeCopied => 'Kod disalin.';
  @override
  String get codeWritten => 'Saya sudah catat';
  @override
  String signedInAs(String name) => 'Log masuk sebagai $name';
  @override
  String get savedOnline => 'Disimpan dalam talian';
  @override
  String savedOnlineAt(String when) => 'Perubahan terakhir disimpan: $when';
  @override
  String get savingOnline => 'Sedang menyimpan…';
  @override
  String get notSavedYet => 'Belum disimpan dalam talian';
  @override
  String get noInternet =>
      'Tiada internet sekarang. Rekod anda selamat dalam pelayar ini dan akan disimpan apabila ada sambungan.';
  @override
  String get tryAgain => 'Cuba semula';
  @override
  String get noConnection =>
      'Tidak dapat menghubungi pelayan. Semak internet anda dan cuba semula.';
  @override
  String get wrongSignIn => 'Nama akaun atau kata laluan salah.';
  @override
  String get wrongCode => 'Nama akaun atau kod pemulihan salah.';
  @override
  String get nameTaken =>
      'Nama itu sudah digunakan. Pilih nama lain, atau log masuk jika ia milik anda.';
  @override
  String get tooManySignIns =>
      'Terlalu banyak percubaan. Tunggu 15 minit, kemudian cuba semula.';
  @override
  String get signedOutOnline =>
      'Anda telah dilog keluar. Log masuk semula untuk terus menyimpan dalam talian.';
  @override
  String get onlineTooBig =>
      'Rekod terlalu banyak untuk disimpan dalam talian. Buat fail sandaran.';
  @override
  String get onlineTooNew =>
      'Salinan dalam talian dibuat oleh versi lebih baharu. Tutup halaman ini dan buka semula.';
  @override
  String get onlineDamaged =>
      'Salinan dalam talian tidak dapat dibaca. Tiada apa-apa di sini yang berubah.';
  @override
  String get onlineChanged =>
      'Rekod anda berubah ketika ini sedang berjalan. Cuba semula.';
  @override
  String get chooseTitle => 'Rekod mana yang anda mahu guna?';
  @override
  String get chooseWhy =>
      'Rekod diubah di dua tempat. Yang tidak dipilih disimpan selama 30 hari dalam simpanan lama.';
  @override
  String get copyHere => 'Dalam pelayar ini';
  @override
  String get copyOnline => 'Salinan dalam talian';
  @override
  String copyHas(int nights, int txs, int bills) =>
      '$nights malam berniaga, $txs transaksi, $bills bil';
  @override
  String get copyEmpty => 'Tiada rekod: sudah dipadam';
  @override
  String copyFrom(String when) => 'Disimpan $when';
  @override
  String get useThis => 'Guna yang ini';
  @override
  String get olderSaves => 'Simpanan lama';
  @override
  String get noOlderSaves => 'Belum ada simpanan lama.';
  @override
  String goBackAsk(String when, String what) =>
      'Kembali kepada simpanan $when? Ia ada $what. Rekod sekarang disimpan dalam simpanan lama.';
  @override
  String get goBack => 'Kembali kepadanya';
  @override
  String get wentBack => 'Siap. Anda kembali kepada simpanan itu.';
  @override
  String get signOut => 'Log keluar';
  @override
  String get signOutAsk =>
      'Rekod anda disimpan dalam talian dahulu, kemudian dibuang daripada pelayar ini. Log masuk semula untuk melihatnya.';
  @override
  String get signOutNotSaved =>
      'Belum dilog keluar kerana rekod terbaharu belum disimpan dalam talian. Sambung ke internet dan cuba semula.';
  @override
  String get notMyAccount => 'Guna akaun lain';
  @override
  String notMyAccountAsk(String name) =>
      'Ini membuang rekod $name daripada pelayar ini. Perubahan yang belum disimpan dalam talian akan hilang.';
  @override
  String get removeHere => 'Buang daripada pelayar ini';
  @override
  String get deleteAccount => 'Padam akaun dalam talian';
  @override
  String get deleteAccountWhy =>
      'Memadam akaun dan semua salinan rekod anda dalam talian. Rekod dalam pelayar ini kekal.';
  @override
  String get deleteAccountAsk =>
      'Padam akaun dalam talian anda? Ini tidak boleh dibatalkan.';
  @override
  String get accountDeleted => 'Akaun dalam talian dipadam.';
  @override
  String get photoOnlyInApp =>
      'Buat masa ini, gambar hanya boleh dibaca dalam aplikasi Android. Di sini, taip sendiri.';
  @override
  String get backupWhyWeb =>
      'Fail sandaran menyimpan semua rekod: malam berniaga, bayaran QR, duit dan kongsi bil. Simpan satu di luar pelayar ini, walaupun anda simpan dalam talian.';
  @override
  String get deleteAllWhyWeb =>
      'Memadam setiap malam berniaga, bayaran QR, transaksi, kongsi bil dan butiran gerai daripada pelayar ini. Jika anda sudah log masuk, semua salinan dalam talian turut dipadam. Buat fail sandaran dahulu jika anda mungkin perlukannya.';
  @override
  String get deleteAllAskWeb =>
      'Padam semua rekod di sini dan dalam talian? Ini tidak boleh dibatalkan.';
  @override
  List<String> get dataFactsWeb => const [
    // Keep in step with docs/privacy-policy.md.
    'Rekod anda disimpan dalam pelayar ini. Tiada apa-apa disimpan dalam talian kecuali anda buat akaun.',
    'Dengan akaun, satu salinan rekod disimpan dalam pelayan kami di Cloudflare. Hanya orang yang log masuk ke akaun anda boleh membukanya dalam aplikasi.',
    'Kami tidak menjual atau berkongsi rekod anda.',
    'Penyata dibaca dalam pelayar ini dan tidak dihantar ke mana-mana.',
    'Mengosongkan pelayar memadam rekod di dalamnya. Salinan dalam talian kekal sehingga anda memadamnya.',
  ];
}
