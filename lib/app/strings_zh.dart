import '../money/categories.dart';
import 'strings_en.dart';

/// Simplified Chinese, plain words as Malaysian Chinese sellers use them.
/// Full Chinese: no English mixed in, except names (DuitNow, WhatsApp, QR,
/// PIN, PDF, CSV, SST).
/// No line here may promise sellers more earnings: facts and working only.
class WordsZh implements WordsEn {
  const WordsZh();

  @override
  String get appName => 'Share2 Money';

  // Tabs
  @override
  String get tabStall => '摊位';
  @override
  String get tabMoney => '钱';
  @override
  String get tabAdd => '添加';
  @override
  String get tabCalendar => '日历';
  @override
  String get tabMe => '我';

  // Common
  @override
  String get save => '保存';
  @override
  String get cancel => '取消';
  @override
  String get delete => '删除';
  @override
  String get edit => '修改';
  @override
  String get enterAmount => '请输入金额';
  @override
  String get amountHint => '请输入金额，例如 12.50';
  @override
  String get moreThanZero => '金额要大于 RM0.00';
  @override
  String get enterNumber => '请输入整数';
  @override
  String get somethingWrong => '出了点问题，请再试一次。';

  // Stall: setup
  @override
  String get stallTitle => '今晚';
  @override
  String get stallEmpty => '每晚是赚还是亏';
  @override
  String get stallEmptyHint => '摊位资料只需填一次。之后每晚：开摊、收摊，再看是赚还是亏。';
  @override
  String get setUpStall => '设置我的摊位';
  @override
  String get trySample => '或试试示范摊位';
  @override
  String get setupTitle => '你的摊位';
  @override
  String get stallNameLabel => '摊位名称';
  @override
  String get productLabel => '你卖什么？';
  @override
  String get productHint => '例如：抹茶、汉堡、糕点';
  @override
  String get placesTitle => '你在哪里摆摊';
  @override
  String get placesHint => '添加每个夜市和它每晚的摊位费。按月或按年付？除以你摆摊的晚数。';
  @override
  String get placeName => '地点';
  @override
  String get stallFee => '每晚摊位费';
  @override
  String get addPlace => '再添加一个地点';
  @override
  String get removePlace => '移除地点';
  @override
  String get needStallName => '请给摊位取个名字';

  // 营业日
  @override
  String get editStallHint => '地点、摊位费、营业日和收市提醒';
  @override
  String get jadualDays => '哪几天在这里摆摊？';
  @override
  String get closesAt => '收市时间';
  @override
  String get setClosing => '设定收市时间';
  @override
  String get clearClosing => '不设收市时间';
  @override
  String get closingReminder => '收市前提醒我算账';
  @override
  String get closingReminderHelp => '营业日每次收市前30分钟提醒。只在这部手机上。';
  @override
  String get closingReminderNeedsJadual => '请先为一个地点选好营业日和收市时间。';
  @override
  String get onTimeAsk => '要准时响吗？';
  @override
  String get onTimeWhy =>
      '安卓可能会晚响，最多晚 1 小时，那时你可能已经收摊。想准时响，请在下一页打开 Share2 Money 的开关。';
  @override
  String get notNow => '以后再说';
  @override
  String get openSettings => '打开设置';
  @override
  String get reminderOff => 'Share2 Money 的通知已关闭。请在手机设置里打开，才能收到提醒。';
  @override
  String get reminderTitle => '快收市了？';
  @override
  String reminderBody(List<String> places) =>
      '${places.join('、')} 30分钟后收市。数一数钱箱，在 Share2 Money 收摊，看看赚还是亏。';
  @override
  String get reminderChannel => '收市时间';
  @override
  String get reminderChannelHelp => '营业日夜市收市前的提醒';
  @override
  String tonightOnJadual(String places) => '今晚：$places';
  @override
  String closesAtText(String time) => '$time 收市';
  @override
  List<String> get weekdayShort => const [
    '周一',
    '周二',
    '周三',
    '周四',
    '周五',
    '周六',
    '周日',
  ];
  @override
  List<String> get weekdayLong => const [
    '星期一',
    '星期二',
    '星期三',
    '星期四',
    '星期五',
    '星期六',
    '星期日',
  ];

  // Stall: tonight
  @override
  String get readyTonight => '今晚准备开摊了吗？';
  @override
  String get startSelling => '开摊';
  @override
  String get packUp => '收摊';
  @override
  String get anotherStall => '今晚再开一个摊位';
  @override
  String sellingAt(String place, String time) =>
      place.isEmpty ? '$time 开始摆摊' : '$time 开始在 $place 摆摊';
  @override
  String get startedYesterday => '之前的晚上开摊的';
  @override
  String get tapForWorking => '点一下看完整算法';
  @override
  String get lastNights => '最近几晚';
  @override
  String get noNightsYet => '收摊后，每晚的记录会显示在这里。';
  @override
  String get report => '报告';
  @override
  String get reportHint => '最好的地点、销售走势和正在用的存货';
  @override
  String get boughtStock => '进货';
  @override
  String get boughtStockHint => '把大批进货的成本分摊到能用的每一晚';
  @override
  String paymentsToCheck(int n) => '$n 笔付款待确认';
  @override
  String get clearSample => '清除示范摊位';
  @override
  String get sampleNote => '你正在看示范摊位。';

  // Start selling
  @override
  String get wherePlace => '你在哪里摆摊？';
  @override
  String get noPlace => '其他地方';
  @override
  String get floatStart => '开摊现金';
  @override
  String get floatStartHelp => '第一单生意之前先数好现金。';
  @override
  String get runBy => '谁看摊？';
  @override
  String get runByHint => '如果是你自己，可以不填';

  // Fix a stall
  @override
  String get editStallTitle => '修改这个摊位';
  @override
  String get floatEnd => '现在钱箱里的现金';
  @override
  String get floatEndHelp => '全部都数，包括开摊现金。';
  @override
  String get soldLabel => '卖出数量';
  @override
  String get soldHelp => '可不填。填了可以看每份的价钱和利润。';
  @override
  String get cashForSupplies => '今晚从钱箱付的';
  @override
  String get cashForSuppliesHelp => '冰、煤气等等。';
  @override
  String get cashTaken => '你自己拿走的现金';
  @override
  String get cashTakenHelp => '这也是卖来的钱，所以算进销售。';
  @override
  String get deleteStall => '删除这个摊位';
  @override
  String get deleteStallAsk => '删除这个摊位和它的数字吗？';

  // Easy stall night: one question on each screen
  @override
  String get back => '返回';
  @override
  String get next => '下一步';
  @override
  String get done => '完成';
  @override
  String get fix => '修改';
  @override
  String get numberPoint => '小数点';
  @override
  String lastNightOut(String day, String result) => '上次摆摊：$day，$result';
  @override
  String feeLine(String fee) => '摊位费 $fee';
  @override
  String get newPlace => '新地点';
  @override
  String startWith(String amount) => '开摊现金 $amount';
  @override
  String get floatSame => '钱箱里的现金，和上次一样';
  @override
  String get floatSet => '钱箱里的现金';
  @override
  String get floatAsk => '开摊时有多少现金？';
  @override
  String get stallMore => '最近几晚、报告和进货';
  @override
  String get whichStall => '哪个摊位？';
  @override
  String packUpStep(int n) => '收摊，第 $n 步，共 4 步';
  @override
  String cashAskHelp(String start) => '全部都数，包括开摊时的 $start。';
  @override
  String cashLow(String start) => '比开摊时的 $start 还少。全部都数了吗？';
  @override
  String get qrAsk => '今晚 QR 收了多少？';
  @override
  String get qrAskHelp => '看电子钱包或银行应用里的总数。';
  @override
  String qrAskHave(int n, String sum) => '你已经加了 $n 笔付款，共 $sum。请填整晚的总数，包括这些付款。';
  @override
  String qrAskAgain(String sum) => '这一晚你之前填了 $sum。请填所有摊位的总数。';
  @override
  String qrTooLow(String sum) => '你已经加了 $sum 的 QR 付款，所以总数不能更少。';
  @override
  String get noQrTonight => '今晚没有 QR';
  @override
  String get paidAsk => '有从钱箱拿钱付东西吗？';
  @override
  String get paidAskHelp => '冰、煤气、塑料袋。这些会算进成本。';
  @override
  String get paidAskHelpFee => '冰、煤气、帮手的工钱。不包括摊位费。';
  @override
  String feeFromBox(String fee) => '摊位费 $fee 是从钱箱付的';
  @override
  String get nothingPaid => '没有';
  @override
  String get goodsAsk => '今晚的货成本多少？';
  @override
  String get goodsAskHelp => '鸡肉、米、杯子，或卖掉的货。从钱箱付的不用再写。';
  @override
  String goodsStock(String sum) => '已进的存货（今晚 $sum）已经算进去了。';
  @override
  String goodsLast(String sum) => '上次：$sum。';
  @override
  String get noGoods => '没有其他成本';
  @override
  String get seeResult => '看结果';
  @override
  String tonightIs(bool loss) => loss ? '今晚亏了' : '今晚赚了';
  @override
  String resultIs(String word) => '$word = 销售 − 成本';
  @override
  String get nightSaved => '已保存，日历里也有。';
  @override
  String get addDetails => '加上卖出数量或其他资料';
  @override
  String get qrTotalLabel => '整晚的 QR 收入';
  @override
  String get qrTotalHelp => '所有摊位加起来。';
  @override
  String qrUsesTotal(String total, String sum, int n) =>
      'QR $total = 你填的总数。下面的 $n 笔付款（$sum）已经包括在内，不会再加一次。';
  @override
  String qrUsesPayments(String total, String sum, int n) =>
      'QR $sum = 下面的 $n 笔付款。这比你填的总数（$total）多，所以不用你填的总数。';
  @override
  String inTotalAsk(String total) => '这一晚你填了 QR 总数 $total。这笔付款已经包括在内吗？';
  @override
  String get inTotalYes => '已经包括';
  @override
  String get inTotalNo => '另外加上';

  // Night detail
  @override
  String get nightTitle => '当晚';
  @override
  String get notSelling => '这晚没有摆摊';
  @override
  String get notSellingHelp => '摊位的数字不算进赚和亏，但会保留。用 QR 付的成本仍然会算。';
  @override
  String get restDay => '休息日';
  @override
  String get whyRest => '原因？（可选）';
  @override
  String get hujan => '下雨';
  @override
  String get takBuka => '夜市没开';
  @override
  String get restHujan => '休息日：下雨';
  @override
  String get restTakBuka => '休息日：夜市没开';
  @override
  String get addMissedNight => '为这一晚补上摊位';
  @override
  String get addMissedNightHelp => '忘了开始？现在用你数过的钱补上。';
  @override
  String get cashSalesLabel => '现金销售';
  @override
  String get qrSalesLabel => 'QR 销售';
  @override
  String get salesLabel => '销售';
  @override
  String get costsLabel => '成本';
  @override
  String get stallFees => '摊位费';
  @override
  String get suppliesCash => '从钱箱付的';
  @override
  String get goodsCost => '货的成本';
  @override
  String get qrOut => '用 QR 付的';
  @override
  String get stockUsed => '用掉的存货';
  @override
  String get otherCosts => '其他成本';
  @override
  String get splitBySold => 'QR 收入和共同成本按卖出数量分';
  @override
  String get splitByCash => 'QR 收入和共同成本按现金销售分';
  @override
  String get qrPayments => 'QR 付款';
  @override
  String get qrToCheck => '待确认';
  @override
  String get qrChecked => '已确认';
  @override
  String get qrHow => '生意付款会算进当晚的赚或亏。私人付款不算进摊位，会显示在“钱”里。';
  @override
  String get noQr => '还没有 QR 付款。它们来自你在“钱”里上传的电子钱包或银行结单，也可以在这里添加。';
  @override
  String get allChecked => '全部已确认。';
  @override
  String get addQr => '添加 QR 付款';
  @override
  String get customerPaid => '顾客付给我';
  @override
  String get iPaid => '我付出去';
  @override
  String get whatForOptional => '用途？（可不填）';
  @override
  String get time => '时间';
  @override
  String get markBusiness => '生意';
  @override
  String get markPersonal => '私人';
  @override
  String get guessedBusiness => '算作生意（猜的）';
  @override
  String get deleteQr => '删除这笔付款';
  @override
  String get deleteQrAsk => '删除这笔付款？';
  @override
  String get fromStatement => '来自结单';
  @override
  String maybeSame(String what) => '好像和已有的付款一样：$what。还是要添加吗？';
  @override
  String get addAnyway => '照样添加';
  @override
  String get business => '生意';
  @override
  String get personal => '私人';
  @override
  String get nothingThisNight => '这晚没有记录。';

  // Bought stock
  @override
  String get stockTitle => '进货';
  @override
  String get stockName => '你买了什么？';
  @override
  String get stockNameHint => '例如：抹茶粉 1kg';
  @override
  String get stockCost => '总成本';
  @override
  String get stockNights => '可以用几晚？';
  @override
  String get stockBoughtOn => '购买日期';
  @override
  String stockPreview(String per, String cost, int nights) =>
      '每晚 $per = $cost ÷ $nights 晚';
  @override
  String get stockSaved => '已保存。成本会分摊到这些晚上。';

  // Report
  @override
  String get reportTitle => '报告';
  @override
  String get bestSpots => '最好的地点';
  @override
  String get bestSpotsSub => '平均每晚利润';
  @override
  String get bestSpotsHow => '平均 = 那个地点的总利润 ÷ 在那里的晚数。';
  @override
  String get bestSpotsEmpty => '开摊时选地点，你的地点就会显示在这里。';
  @override
  String get noPlaceSet => '没有选地点';
  @override
  String nightsCount(int n) => '$n 晚';
  @override
  String soldPerNight(int n) => '每晚卖 $n 份';
  @override
  String get trend => '走势';
  @override
  String get trendSub => '最近 4 个星期';
  @override
  String get trendEmpty => '摆摊大约 8 个星期后，这里会显示销售是升还是跌。';
  @override
  String get stockInUse => '正在用的存货';
  @override
  String get stockInUseEmpty => '有大批进货吗？在这里添加，成本会分摊到能用的每一晚。';
  @override
  String stockUsedOf(int used, int nights) => '已用 $used / $nights 晚';

  // Money
  @override
  String get moneyTitle => '这个月';
  @override
  String get moneyEmptyTitle => '看看你的钱花去哪里';
  @override
  String get moneyEmptyHint => '先从小的开始。手动添加今天的花费，或上传一份银行结单。';
  @override
  String get trySampleMoney => '或试试示范结单';
  @override
  String get sampleMoneyLoaded => '已载入 3 个月的 Maybank 和 TNG eWallet 示范结单';
  @override
  String get sampleMoneyBanner => '你正在看示范结单。';
  @override
  String get clearSampleMoney => '清除示范';
  @override
  String get spent => '花费';
  @override
  String get moneyMore => '钱花去哪里、结单';
  @override
  String get spendAsk => '多少钱？';
  @override
  String get spendAskHelp => '你自己的花费，不是摊位的成本。';
  @override
  String spendWhat(String amount) => '$amount 花在哪里？';
  @override
  String incomeWhat(String amount) => '$amount 从哪里来？';
  @override
  String oneTapSaves(String day) => '点一下就保存到 $day。';
  @override
  String get addNote => '加备注';
  @override
  String get note => '备注';
  @override
  String get isMoneyIn => '这是进账';
  @override
  String savedAs(String what, String amount) => '已保存：$what $amount';

  // Add spending, for the stall
  @override
  String get forMyStall => '摊位用的';
  @override
  String get forMyStallHelp => '用自己的钱付，不是从钱箱拿。会从那晚的盈利里扣掉。';
  @override
  String stallCostSaved(String amount, String from) =>
      '已保存为摊位成本：$amount。算在 $from 起的第一个营业夜。收摊时不用再写。';
  @override
  String get stallGoods => '摊位的货';
  @override
  String removeCostAsk(String what) => '$what：删除这笔成本吗？一起分摊的其他晚上也会改变。';

  @override
  String get undo => '撤销';
  @override
  String get moneyIn => '进账';
  @override
  String get moneyOut => '支出';
  @override
  String netWorking(String net, String inn, String out) =>
      '净额 $net = 进 $inn − 出 $out';
  @override
  String get topUpsNote => '充值、你设为不计算的记录和摊位付款都不算在内。';
  @override
  String get whereItWent => '钱花去哪里';
  @override
  String percentWorking(String total) => '% = 类别 ÷ 总支出 $total';
  @override
  String get noSpendingMonth => '这个月没有支出。';
  @override
  String get recent => '最近';
  @override
  String get seeAll => '查看全部';
  @override
  String get nothingYet => '这里还没有记录。';
  @override
  String get allTransactions => '全部交易';
  @override
  String get theNumbers => '数字分析';
  @override
  String get theNumbersHint => '这个月的事实，附上算法。';
  @override
  String get noMoneyData => '先添加花费或上传结单，数字就会显示在这里。';
  @override
  String get searchTx => '搜索 Shopee、GrabFood、Maybank…';
  @override
  String txCount(int n, String inn, String out) => '$n 笔交易 · 进 $inn · 出 $out';
  @override
  String get tapTxHint => '点一笔可以换类别，或设为不计算。';
  @override
  String get noMatches => '找不到。';
  @override
  String get category => '类别';
  @override
  String get leaveOut => '不算进总数';
  @override
  String get leaveOutHint => '例如在你自己的户口之间转钱。';
  @override
  String get leftOut => '不计算';
  @override
  String get deleteTx => '删除交易';
  @override
  String get deleteTxAsk => '删除这笔交易吗？';
  @override
  String get whatForHint => '椰浆饭、Grab、汽油…';
  @override
  String get date => '日期';
  @override
  String get amount => '金额';
  @override
  String get savedTx => '已保存';

  // Upload statement
  @override
  String get uploadTitle => '上传结单';
  @override
  String get whichBank => '哪家银行或电子钱包？';
  @override
  String get chooseStatement => '选择你的结单';
  @override
  String get chooseStatementHint => '网上银行的 PDF，或导出的 CSV';
  @override
  String get statementPrivate => '结单只在这部手机里读取，不会发送到任何地方。';
  @override
  String reading(String name) => '正在读取 $name…';
  @override
  String get pdfLocked => '这个 PDF 有密码。请输入密码（通常是你的身份证号码或出生日期）。';
  @override
  String get pdfWrongPassword => '密码不对，请再试一次。';
  @override
  String get password => '密码';
  @override
  String get unlock => '打开并读取';
  @override
  String get passwordNotSaved => '密码只用一次来打开文件，不会保存。';
  @override
  String get pdfScanned => '这个 PDF 看起来是扫描的图片。请改为拍下结单（用结单照片），或试试导出的 CSV。';
  @override
  String get noRowsFound => '这个文件里找不到交易。请试试银行导出的 CSV。';
  @override
  String get wrongFileType => '请选择 PDF 或 CSV 文件。';
  @override
  String get couldNotRead => '无法读取这个文件。';
  @override
  String foundRows(int n) => '找到 $n 笔交易';
  @override
  String alreadyAdded(int n) => '$n 笔已添加过（没有打勾）';
  @override
  String get untickWrong => '看起来不对的，请取消打勾。';
  @override
  String get already => '已添加过';
  @override
  String addRows(int n) => '添加 $n 笔交易';
  @override
  String addedRows(int n) => '已添加 $n 笔交易';
  @override
  String qrFromStatement(int made, int matched) =>
      '。摊位 QR：$made 笔新的'
      '${matched > 0 ? '，$matched 笔已有（只算一次）' : ''}。';
  @override
  String get stallQrTag => '摊位 QR';
  @override
  String get sameQrTag => '和已有的 QR 付款一样';
  @override
  String get stallLabel => '摊位';
  @override
  String get yourStatements => '你的结单';
  @override
  String bankRange(int n, String from, String to) => '$n 笔交易 · $from – $to';
  @override
  String get remove => '移除';
  @override
  String removeBankAsk(String bank) => '移除所有上传的 $bank 交易吗？';

  // Money calendar
  @override
  String get greenDays => '绿色';
  @override
  String get orangeDays => '橙色';
  @override
  String get redDays => '红色';
  @override
  String days(int n) => '$n 天';
  @override
  String greenMeans(String threshold) => '有 $threshold 或以上的薪水或收入进账';
  @override
  String orangeMeans(String limit) => '正常：花费不超过 $limit';
  @override
  String redMeans(String limit) => '花费超过 $limit';
  @override
  String limitIs(String limit, String how) => '每日限额 $limit = $how。';
  @override
  String get fixedNotCounted => '租金和账单不算进限额。';
  @override
  String get moneyLegend => '+ 大笔进账 · • 正常 · ! 超过限额';
  @override
  String get change => '更改';
  @override
  String get noTxDay => '这天没有交易。';
  @override
  String get salaryDay => '大笔进账。';
  @override
  String overBy(String over, String spent, String limit) =>
      '超过限额 $over = $spent − $limit。';
  @override
  String toSpare(String spare, String limit, String spent) =>
      '在限额内，还剩 $spare = $limit − $spent。';
  @override
  String get noDailySpending => '没有日常花费。';
  @override
  String fixedLeftOut(String fixed) => '固定账单 $fixed 不算在内。';
  @override
  String get close => '关闭';

  // Money settings
  @override
  String get moneySettings => '日历颜色';
  @override
  String get moneySettingsHint => '每日花费限额和大笔进账';
  @override
  String get ownLimit => '每日花费限额 · 超过就显示红色';
  @override
  String ownLimitHint(String now, String how) => '现在 $now = $how。不填就自动计算。';
  @override
  String get salaryThreshold => '收入至少多少显示绿色';

  // Calendar
  @override
  String get calendarStall => '摊位';
  @override
  String get calendarMoney => '钱';
  @override
  String get calendarEmptyHint => '每天的摆摊和花费会显示在这里。';
  @override
  String get calendarStallEmpty => '开始摆摊后，每晚赚或亏会显示在这里。';
  @override
  String get calendarLegend => '+ 赚 · − 亏 · × 休息日 · • 营业日';
  @override
  String get sellingDay => '营业日';
  @override
  String get tapADay => '点一天，这里会显示。';
  @override
  String get colourMeaning => '颜色的意思';
  @override
  String get prevMonth => '上个月';
  @override
  String get nextMonth => '下个月';
  @override
  String get monthConclusion => '本月总结';
  @override
  String get stallMadeMoney => '你的摊位这个月赚钱';
  @override
  String get stallLostMoney => '你的摊位这个月亏钱';
  @override
  String get stallBrokeEven => '你的摊位这个月打平';
  @override
  String get profitLabel => '利润';
  @override
  String get perNight => '每晚';
  @override
  String get fullBreakdown => '完整明细';
  @override
  String get soldItems => '卖出';
  @override
  String get avgPrice => '平均价钱';
  @override
  String get costEach => '每份成本';
  @override
  String get profitEach => '每份利润';
  @override
  String eachItem(int sold, String price, String cost, String profit) =>
      '卖出 $sold 份。每份：价钱 $price，成本 $cost，利润 $profit';
  @override
  String get bestNight => '最好的一晚';
  @override
  String get worstNight => '最差的一晚';
  @override
  String get beforeYourTime => '利润还没扣掉你自己的人工。';
  @override
  String get noNightsInMonth => '这个月没有摆摊。';

  // Me
  @override
  String get meTitle => '我';
  @override
  String get meEmptyHint => '你的名字和摊位资料会显示在这里。';
  @override
  String get editStall => '摊位资料';

  // + sheet
  @override
  String get addTitle => '你要添加什么？';
  @override
  String get addDoneTonight => '今晚收摊';
  @override
  String get addQrPayment => '添加 QR 付款';
  @override
  String get addBoughtStock => '进货';
  @override
  String get addSpending => '添加花费';
  @override
  String get addRead => '读取结单或 TNG 截图';
  @override
  String get addStatement => '上传结单';
  @override
  String get addSplitBill => '分账';
  @override
  String get loadError => '无法读取你的记录。请关闭应用再打开。';
  @override
  String get comingSoon => '还没做好，以后的更新会有。';
  @override
  String get setUpFirst => '请先在“摊位”页设置你的摊位。';

  // Split bill
  @override
  String get me => '我';
  @override
  String get splitTitle => '分账';
  @override
  String get splitNew => '分一张新账单';
  @override
  String get trySampleReceipt => '试试示范收据';
  @override
  String get sampleReceipt => '示范收据';
  @override
  String get billTitleLabel => '是什么账单？';
  @override
  String get billTitleHint => '店名，例如 Restoran Ali';
  @override
  String get splitStart => '有收据吗？';
  @override
  String get splitStartHelp => '拍张照片，应用会在这部手机上读取项目和价格。';
  @override
  String get typeItems => '没有收据：自己输入项目';
  @override
  String get tapWhatYouHad => '点你吃了什么';
  @override
  String tapWhatHad(String name) => '点 $name 吃了什么';
  @override
  String get tapHelp => '两个人可以点同一个项目，应用会平分价钱。';
  @override
  String get nobodyYet => '还没有人点';
  @override
  String itemsLeft(int n) => '还有 $n 项';
  @override
  String get seeShares => '看每人付多少';
  @override
  String allTaken(int n) => '$n 份都有人点了。先去掉一份；如果是一起分的，请选“$everyone”。';
  @override
  String get everyone => '所有人';
  @override
  String get tapWhatShared => '点大家一起分的';
  @override
  String get billKept => '还没完成。账单会保留到你关闭应用为止。';
  @override
  String continueBill(String title) => '继续：$title';
  @override
  String get whoPaysWhat => '每人付多少';
  @override
  String get youPaid => '你付账';
  @override
  String get youPaidTheBill => '你付了账单';
  @override
  String get paysYou => '付给你';
  @override
  String stillOwedToYou(String amount) => '还欠你 $amount';
  @override
  String get total => '合计';
  @override
  String get quickAskHelp => '你们一起分的饮料或菜的价钱。';
  @override
  String get addFriend => '添加朋友';
  @override
  String get friendName => '名字';
  @override
  String get rename => '改名';
  @override
  String get addItem => '添加项目';
  @override
  String get editItem => '修改项目';
  @override
  String get itemName => '项目';
  @override
  String get itemPrice => '单价';
  @override
  String get itemQty => '数量';
  @override
  String get removeItem => '移除项目';
  @override
  String get untapOne => '减一份';
  @override
  String unitsLeft(int n) => n == 0 ? '全部有人点了' : '还剩 $n 份';
  @override
  String sharedBy(int n) => '$n 人一起分';
  @override
  String get shareItem => '这份一起分';
  @override
  String get changeSharers => '更改谁一起分';
  @override
  String whoShared(String item) => '谁一起分 $item？';
  @override
  String get tickWhoShared => '请至少勾选一个人。';
  @override
  String equalShare(String total, int n, String each) =>
      '$total ÷ $n 人 = 每人 $each';
  @override
  String amountRange(String low, String high) => '$low 到 $high';
  @override
  String get chargesAfter => '服务费和 SST 之后再加。';
  @override
  String onlyOneShares(String name, String item) =>
      '$item 只有 1 个人（$name），所以全部由这个人付。';
  @override
  String get quickSplit => '分一杯饮料或一道菜';
  @override
  String get quickName => '是什么？（可不填）';
  @override
  String get quickItem => '一起分的饮料';
  @override
  String get whoSharedIt => '谁一起分？';
  @override
  String get quickNeeds => '勾选谁一起分，或添加朋友。';
  @override
  String get chargesTitle => '服务费和 SST';
  @override
  String get chargesAmounts => '收据上的金额';
  @override
  String get chargesRates => '百分比';
  @override
  String get serviceAmount => '服务费（RM）';
  @override
  String get sstAmount => 'SST（RM）';
  @override
  String get serviceRate => '服务费 %';
  @override
  String get sstRate => 'SST %';
  @override
  String get receiptTotal => '收据上印的总数';
  @override
  String get chargesHowAmounts => '按每个人吃了多少来分。';
  @override
  String get chargesHowRates => '服务费和 SST 都只按食物价钱算。';
  @override
  String get rateHint => '请输入百分比，例如 6 或 10';
  @override
  String get whoPaid => '谁付了账单？';
  @override
  String receiptMatches(String total) => '收据总数 $total 和账单一样。';
  @override
  String receiptDiffers(String printed, String bill) =>
      '收据总数 $printed，算出来是 $bill。请检查价钱、服务费和 SST。';
  @override
  String get paidTheBill => '付了账单';
  @override
  String pays(String name) => '付给 $name';
  @override
  String get roundingNote => '进位不会让付账的人吃亏：最多只多 RM0.01。';
  @override
  String get saveBill => '保存账单';
  @override
  String get startOver => '重新开始';
  @override
  String get billSaved => '账单已保存';
  @override
  String paidBack(int paid, int n) => '$n 人中 $paid 人已还';
  @override
  String stillOwedTo(String amount, String name) => '还欠 $name $amount';
  @override
  String get allSettled => '全部还清';
  @override
  String whatTheyHad(String name) => '$name 的明细';
  @override
  String sendTo(String name) => '发给 $name';
  @override
  String get sendToGroup => '发到群组';
  @override
  String get copySummary => '复制摘要';
  @override
  String get copied => '已复制';
  @override
  String get noWhatsApp => '无法打开 WhatsApp，信息已经复制。';
  @override
  String get markPaid => '标记为已付';
  @override
  String get paid => '已付';
  @override
  String get deleteBill => '删除账单';
  @override
  String get deleteBillAsk => '删除这张账单吗？删除后不能恢复。';
  @override
  String ownShare(String amount) => '自己的份 $amount';
  @override
  String get whatYouHad => '你吃了什么';
  @override
  String get yourBills => '你的账单';
  @override
  String get noBills => '还没有保存的账单。分账后保存，就会显示在这里。';
  @override
  String get searchBills => '搜索店名或朋友的名字';
  @override
  String get filterAll => '全部';
  @override
  String get filterOwed => '还没还清';
  @override
  String get filterPaid => '已还清';
  @override
  String get noBillsMatch => '找不到账单。';
  @override
  String get friendsOweYou => '朋友欠你';
  @override
  String get youOwe => '你欠别人';
  @override
  String acrossPeople(int n) => '还有 $n 份没付';
  @override
  String acrossBills(int n) => '共 $n 张账单';
  @override
  String billLine(String date, String paidBy, int n) =>
      '$date · $paidBy · $n 人';
  @override
  String get allPaidPill => '全部已付';
  @override
  String paidPill(int paid, int n) => '$paid/$n 已付';

  // App lock (step 6)
  @override
  String get appLock => '应用锁';
  @override
  String get appLockHint => '打开应用时要输入 PIN';
  @override
  String get lockWhy => '打开应用，或离开 2 分钟后回来时，要输入 PIN。这样用你手机的人看不到你的钱。';
  @override
  String get setPin => '设置 PIN';
  @override
  String get changePin => '更改 PIN';
  @override
  String get turnOffLock => '关闭应用锁';
  @override
  String get lockOn => '应用锁已开启。';
  @override
  String get useFingerprint => '也可以用指纹解锁';
  @override
  String get fingerprintHint => 'PIN 一样可以用。';
  @override
  String get noFingerprint => '这部手机没有设置指纹，所以只能用 PIN 解锁。';
  @override
  String get choosePin => '选一个 PIN，4 到 6 个数字';
  @override
  String get repeatPin => '再输入一次同样的 PIN';
  @override
  String get pinsDiffer => '两次输入的 PIN 不一样，请重新开始。';
  @override
  String get pinLength => 'PIN 要 4 到 6 个数字。';
  @override
  String get pinSaved => 'PIN 已保存，应用以后会要求输入。';
  @override
  String get lockOff => '应用锁已关闭。';
  @override
  String get enterPin => '请输入 PIN';
  @override
  String get enterOldPin => '请先输入现在的 PIN';
  @override
  String get wrongPin => 'PIN 不对。';
  @override
  String waitToTry(int seconds) => '输入错误太多次，请 $seconds 秒后再试。';
  @override
  String get unlockReason => '解锁 Share2 Money';
  @override
  String get unlockFingerprint => '用指纹';
  @override
  String get forgotPinTitle => '忘记 PIN？';
  @override
  String get forgotPin => '为了保护你的隐私，没有别的办法绕过。请在手机设置里清除这个应用的存储空间，再恢复你最新的备份。';
  @override
  String get ok => '确定';

  // Backup and export (step 6)
  @override
  String get backupTitle => '备份和导出';
  @override
  String get backupHint => '在这部手机以外保留一份记录';
  @override
  String get backupWhy =>
      '你的记录只在这部手机里。备份文件会保存全部：摆摊记录、QR 付款、钱和分账。把它存到 Google Drive 或发给自己，手机不见了记录也还在。';
  @override
  String get makeBackup => '现在备份';
  @override
  String get restoreBackup => '从备份恢复';
  @override
  String lastBackup(String when) => '上次备份：$when';
  @override
  String get noBackupYet => '还没有备份。';
  @override
  String backupDue(int nights) => '有 $nights 晚的记录只存在这部手机里。点这里备份。';
  @override
  String get backupSaved => '备份已保存。';
  @override
  String get exportCsv => '导出到 Excel（CSV）';
  @override
  String get exportTxs => '交易';
  @override
  String get exportNights => '摆摊记录';
  @override
  String get exportSaved => '已保存。';
  @override
  String get saveFailed => '无法保存文件，请再试一次。';
  @override
  String restoreAsk(String made, int txs, int nights, int bills) =>
      '恢复 $made 的备份吗？里面有 $txs 笔交易、$nights 晚摆摊和 $bills 张账单。应用里现在的全部记录会被它取代。';
  @override
  String get restore => '恢复';
  @override
  String get restored => '备份已恢复。';
  @override
  String get notBackup => '这个文件不是 Share2 Money 的备份。';
  @override
  String get backupTooNew => '这个备份来自更新的版本。请先更新应用。';
  @override
  String get backupDamaged => '备份文件已损坏，所以没有任何改动。';

  // My QR picture, theme, your data
  @override
  String get myQr => '显示我的 QR';
  @override
  String get myQrHint => '你的 DuitNow / TNG QR，给顾客扫';
  @override
  String get myQrTitle => '我的 QR';
  @override
  String get scanToPay => '用 DuitNow 或 Touch \'n Go 扫码付款';
  @override
  String get noQrYet => '还没有 QR 图片';
  @override
  String get noQrHint => '从相册或截图添加你的 DuitNow 或 TNG QR 图片，之后就可以在这里给顾客看。';
  @override
  String get addQrPicture => '添加 QR 图片';
  @override
  String get changeQrPicture => '更换图片';
  @override
  String get removeQrPicture => '移除图片';
  @override
  String get removeQrAsk => '从应用移除你的 QR 图片吗？';
  @override
  String get qrSaved => 'QR 图片已保存。';
  @override
  String get qrRemoved => 'QR 图片已移除。';
  @override
  String get notAPicture => '这个文件不是应用能读取的图片。';
  @override
  String get pictureBroken => '无法显示这张图片，请重新添加。';
  @override
  String get qrCheckNote => '先检查一次：第一晚开摊前，用另一部手机扫扫看。';

  @override
  String get themeTitle => '主题';
  @override
  String get themeSystem => '跟随手机';
  @override
  String get themeLight => '浅色';
  @override
  String get themeDark => '深色';

  @override
  String get yourData => '你的数据';
  @override
  String get yourDataHint => '记录存在哪里，以及全部删除';
  // Usage counts: asked once on first open, then a switch in Me.
  @override
  String get usageAsk => '可以让我们统计应用的使用情况吗？';
  @override
  String get usageWhat =>
      '这能帮我们知道哪些页面不好用。我们只统计发生了什么事，例如“开摊”或“账单已保存”。统计会发送到 Google Firebase，附上一个随机 ID、你的手机型号和大概地区。';
  @override
  String get usageNever => '绝不发送：RM 金额、赚或亏、名字、你的地点或照片。';
  @override
  String get usageYes => '可以';
  @override
  String get usageNo => '不可以';
  @override
  String get usageLater => '选哪个都一样能用。随时可以在“我”里更改。';
  @override
  String get usageSwitch => '统计应用的使用情况';
  @override
  String get usageSwitchHint => '只统计次数，绝不包括 RM 金额、名字或照片。';
  @override
  List<String> get dataFacts => const [
    // PLACEHOLDER: keep in step with strings_en.dart.
    '你的记录只留在这部手机里。应用没有账号，也不会把你的记录发送到任何地方。',
    '结单和照片都在这部手机里读取。',
    '备份只会存到你选择的地方。',
    '卸载应用会删除这部手机里的全部记录。',
  ];
  @override
  String get privacyPolicy => '隐私政策';
  @override
  String get deleteAll => '删除全部记录';
  @override
  String get deleteAllWhy =>
      '从这部手机删除所有摆摊记录、QR 付款、交易、分账和摊位资料。应用锁会保留。如果以后可能需要，请先备份。';
  @override
  String get deleteAllAsk => '删除这部手机里的全部记录吗？删除后不能恢复。';
  @override
  String get deleteEverything => '全部删除';
  @override
  String get allDeleted => '全部记录已删除。';

  // Reading photos on the phone
  @override
  String get readingPhoto => '正在读取照片…';
  @override
  String get photoFailed => '无法读取这张照片。请再试一次，或自己输入。';
  @override
  String get scanReceipt => '扫描收据';
  @override
  String get receiptFromGallery => '选择收据照片';
  @override
  String get noItemsFound => '照片里找不到项目。请把整张收据放平，在光线好的地方再试，或自己输入。';
  @override
  String get scannedTitle => '从你的照片读取';
  @override
  String get scannedCheck => '请对照收据检查每个项目和价钱。点项目可以修改，漏了的可以添加。';
  @override
  String itemsVsSubtotal(String items, String sub) =>
      '项目加起来是 $items，但收据的小计是 $sub：可能漏了或读错了项目。';
  @override
  String roundingLeftOut(String r, String total) =>
      '收据上的进位（$r）没有算进去，所以账单是 $total。';
  @override
  String notReadRows(int n) => '没有当作项目的行（$n）';

  // TNG screenshots
  @override
  String get addScreenshots => '添加 TNG 截图';
  @override
  String get screenshotsTitle => 'TNG 截图';
  @override
  String get screenshotsWhy =>
      '截下你的 Touch \'n Go eWallet 交易记录，要看得到日期，然后在这里选择。应用在这部手机里读取，添加之前会先给你看找到什么。';
  @override
  String get pickScreenshots => '选择截图';
  @override
  String get pickMoreScreenshots => '选择更多截图';
  @override
  String get noPaymentsFound => '找不到付款。请选择交易记录页面的截图，要看得到日期。';
  @override
  String foundPayments(int n) => '找到 $n 笔付款';
  @override
  String alreadyHaveQr(int n) => '$n 笔好像和已有的付款一样（没有打勾）';
  @override
  String leftOutPayments(int n) => '$n 笔没有放进来：失败、已取消，或截图上没有日期';
  @override
  String get foundCheck => '看起来不对的，请取消打勾。生意还是私人，在“QR 付款”页决定。';
  @override
  String get looksBusiness => '像是生意';
  @override
  String get looksPersonal => '像是私人';
  @override
  String get notSure => '不确定';
  @override
  String addPayments(int n) => '添加 $n 笔付款';
  @override
  String addedQr(int n) => '已添加 $n 笔 QR 付款。请在“QR 付款”里确认。';

  @override
  String get renameOrRemove => '改名或移除';
  @override
  String get holdToRename => '按住名字可以改名或移除。';

  // Statement photos
  @override
  String get statementPhoto => '用结单照片';
  @override
  String get takePhoto => '拍照';
  @override
  String get fromGallery => '从相册选择';
  @override
  String get noRowsInPhoto => '照片里找不到交易。请放平，在光线好的地方拍，要看得到日期和金额。';

  // Money words
  @override
  String get untung => '赚';
  @override
  String get rugi => '亏';

  // Language
  @override
  String get languageTitle => '语言';

  // Dates (intl patterns) and calendar heads, Monday first
  @override
  String get dayPattern => 'M月d日 EEE';
  @override
  String get dayYearPattern => 'y年M月d日 EEE';
  @override
  String get shortDayPattern => 'M月d日';
  @override
  String get monthPattern => 'y年M月';
  @override
  String get timePattern => 'ah:mm';
  @override
  List<String> get weekdayHeads => const ['一', '二', '三', '四', '五', '六', '日'];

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
      '现金销售 $sales = 收摊现金 $end − 开摊现金 $start '
      '+ 从钱箱付的 $supplies + 自己拿走 $taken'
      '${fee == null ? '' : ' + 从钱箱付的摊位费 $fee'}';
  @override
  String get notPackedUp => '还没收摊';
  @override
  String stockWorking(String name, String cost, int nights) =>
      nights == 1 ? '$name：$cost' : '$name：$cost ÷ $nights 晚';
  @override
  String stallWorking(String result, String sales, String costs) =>
      '$result = 销售 $sales − 成本 $costs';
  @override
  String nightWorking(String result, String cash, String qr, String costs) =>
      '$result = 现金 $cash + QR $qr − 成本 $costs';
  @override
  String costsWorking(
    String costs,
    String fees,
    String supplies,
    String qrOut,
    String stock, {
    String? goods,
  }) =>
      '成本 $costs = 摊位费 $fees + 从钱箱付的 $supplies '
      '+ 用 QR 付的 $qrOut + 存货 $stock'
      '${goods == null ? '' : ' + 货的成本 $goods'}';
  @override
  String eachNightWorking(int sold) => '每份 = 当晚总数 ÷ 卖出 $sold 份';
  @override
  String eachMonthWorking(int sold) => '每份 = 当月总数 ÷ 卖出 $sold 份';
  @override
  String monthWorking(String sales, String costs) => '= 销售 $sales − 成本 $costs';
  @override
  String perNightWorking(String profit, int nights, int up, int down) =>
      '= $profit ÷ $nights 晚（$up 晚赚，$down 晚亏）';
  @override
  String spotWorking(String profit, int nights) => '$profit ÷ $nights 晚';
  @override
  String trendWorking(int percent, String how) => percent == 0
      ? '销售和之前 4 个星期差不多：$how'
      : '销售比之前 4 个星期${percent > 0 ? '升' : '跌'} ${percent.abs()}%：$how';
  @override
  String dateAtPlaces(String date, String places) => '$date，$places';

  // Money working
  @override
  String get ownLimitHow => '你自己设的每日限额';
  @override
  String autoLimitHow(String income, String fixed) =>
      '70% ×（平均收入 $income − 固定账单 $fixed）÷ 30 天';
  @override
  String startLimitHow(String limit) => '初始限额 $limit（添加收入后会调整）';
  @override
  String autoLimit(String limit, String how) => '自动：$limit = $how。';
  @override
  String spendingWorking(int percent, int days, String how) {
    final word = percent > 0
        ? '多 $percent%'
        : percent < 0
        ? '少 ${-percent}%'
        : '一样';
    return '花费和上个月 1 到 $days 号比$word：$how';
  }

  @override
  String inAmount(String amount) => '进 $amount';
  @override
  String outAmount(String amount) => '出 $amount';
  @override
  String spentAmount(String amount) => '花费 $amount';

  // The numbers
  @override
  String get savingsRate => '储蓄率';
  @override
  String keptWorking(int rate, String net, String income) =>
      '你留住了收入的 $rate%：净额 $net ÷ 收入 $income。';
  @override
  String overspentWorking(int rate, String net, String income) =>
      '你花的比进账多：净额 $net ÷ 收入 $income = −$rate%。';
  @override
  String get weekendVsWeekday => '周末和平日';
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
      '周末每天花 $weekendAverage（$weekend ÷ $weekendDays 天），'
      '平日每天花 $weekdayAverage（$weekday ÷ $weekdayDays 天）：$times×。';
  @override
  String get fixedCommitments => '固定开销';
  @override
  String fixedWorking(String fixed, int percent, String rest, String spent) =>
      '租金和账单花了 $fixed，占支出的 $percent%。'
      '日常花费是 $rest = $spent − $fixed。';
  @override
  String get overLimitDays => '超额天数';
  @override
  String overLimitWorking(int n, String limit) =>
      '这个月有 $n 天红色，每天都超过每日限额 $limit。';
  @override
  String get regularPayments => '定期付款';
  @override
  String regularWorking(String names) => '这些在两个月或以上都有扣款：$names。';

  @override
  String categoryName(Category c) => switch (c) {
    Category.income => '收入',
    Category.topUp => '充值',
    Category.food => '饮食',
    Category.groceries => '日用杂货',
    Category.transport => '交通',
    Category.shopping => '购物',
    Category.bills => '账单',
    Category.rent => '租金和住家',
    Category.fun => '娱乐和订阅',
    Category.transfers => '转账',
    Category.others => '其他',
  };
  @override
  String get otherBank => '其他';

  // Why a payment was guessed business or personal
  @override
  String get guessSmallQr => '小额 QR 付款，像是顾客';
  @override
  String get guessBigTransfer => '大笔转入，可能是家人或储蓄，不是销售';
  @override
  String get guessReload => '充值或退款，不是销售';
  @override
  String get guessReceived => '收到的钱，可能是顾客';
  @override
  String get guessSupplies => '像是摊位的存货或用品';
  @override
  String get guessPersonal => '像是私人花费';
  @override
  String get guessNotSure => '不确定，请你决定';
  @override
  String get paymentReceived => '收到付款';
  @override
  String get payment => '付款';

  // Split bill working and messages
  @override
  String billWorking(String bill, String food, String? service, String? sst) =>
      '账单 $bill = 食物 $food'
      '${service == null ? '' : ' + 服务费 $service'}'
      '${sst == null ? '' : ' + SST $sst'}';
  @override
  String get serviceCharge => '服务费';
  @override
  String sharedWorking(String name, String each, String total, int people) =>
      '$name（$each$total 平分 ÷ $people）';
  @override
  String chargeEqualWorking(String charge, String total, int people) =>
      '$charge：$total ÷ $people 人';
  @override
  String chargeWorking(String charge, String mine, String food, String total) =>
      '$charge：$mine ÷ 食物 $food × $total';
  @override
  String get rounding => '进位';
  @override
  String get roundingPayer => '进位（付账的人不吃亏）';
  @override
  String get untitledBill => '账单';
  @override
  String namePaid(String name) => '$name付账';
  @override
  String messageHello(String name, String bill, String date) =>
      '嗨 $name！你在 $bill（$date）的份：';
  @override
  String messageTotal(String amount) => '总数：$amount';
  @override
  String messagePay(String payer) => '请付给$payer。谢谢！';
  @override
  String messagePayBack(String payer) => '$payer付了账单。请还：';
  @override
  String get messagePaid => '已付';
  @override
  String get messageEnd => '— 用 Share2 Money 分账';
  @override
  String get meAsPayee => '我';
  @override
  String get meAsPayer => '我';
  @override
  String get subtotal => '小计';
  @override
  String get receiptTotalLine => '总数';

  // PIN pad, for screen readers
  @override
  String pinTyped(int n) => '已输入 $n / 6';

  // Sample stall
  @override
  String get sampleStallName => 'Matcha Mood（示范）';
  @override
  String get samplePowder => '抹茶粉 1kg';
  @override
  String get sampleMilk => '鲜奶 10L';
  @override
  String get sampleCups => '杯子和盖子（500）';

  // CSV export
  @override
  List<String> get csvTxHeader => const [
    '日期',
    '说明',
    '进账 (RM)',
    '支出 (RM)',
    '类别',
    '银行',
    '算进总数',
  ];
  @override
  List<String> get csvNightHeader => const [
    '晚上',
    '地点',
    '卖出',
    '现金销售 (RM)',
    'QR 收入 (RM)',
    '摊位费 (RM)',
    '现金买用品 (RM)',
    '货的成本 (RM)',
    'QR 付出 (RM)',
    '用掉的存货 (RM)',
    '成本 (RM)',
    '利润 (RM)',
    '没有摆摊',
  ];
  @override
  String get csvYes => '是';
  @override
  String get csvNo => '否';
  @override
  String get csvNoStall => '否（摊位）';

  // Fixes from the 23 Dec test
  @override
  String get qrAskAll => '今晚所有摊位的 QR 收了多少？';
  @override
  String get qrAskAllHelp =>
      '请填今晚所有摊位的总数，不只是这一个。总数按各摊位的现金销售来分，'
      '所以在最后一个摊位收摊前，这一摊的份额可能会变。';
  @override
  String get cashBelowZeroTitle => '请检查现金';
  @override
  String cashBelowZero(String working) =>
      '$working。\n\n现金销售不能少于零。请检查盒子里的钱、开摊的钱，以及从盒子里付出的钱。';
  @override
  String get checkAgain => '重新检查';
  @override
  String get changeStart => '修改开摊的钱';
  @override
  String get leavePackUpAsk => '要离开收摊吗？还没有保存。这个摊位会一直开着，直到你收摊。';
  @override
  String get leave => '离开';
  @override
  String get keepPackingUp => '继续收摊';
  @override
  String get addThisNight => '添加这一晚';
  @override
  String get needPlaceName => '请填地点名称';

  @override
  String get tngTitle => 'TNG 手续费计数';
  @override
  String get tngHint => 'TNG 商家 QR 收入和 0.5% 手续费';
  @override
  String tngThisMonth(String sum, String limit) => 'TNG 本月：$sum / $limit';
  @override
  String get tngAsk => '其中多少是 TNG 商家 QR 收的？';
  @override
  String get tngNone => '没有';
  @override
  String get tngAll => '全部';
  @override
  String get tngPart => '一部分';
  @override
  String tngPartOf(String sum) => '一部分：$sum';
  @override
  String get tngPartAsk => 'TNG 收了多少？';
  @override
  String get tngPartHelp => '只填付到你的 TNG 商家 QR 的钱，不包括银行 QR 和个人 QR。';
  @override
  String tngTooMuch(String sum) => 'TNG 的部分（$sum）不能多过全部 QR 收入。';
  @override
  String get tngCollected => '经你的 TNG 商家 QR 收的钱';
  @override
  String tngOfLimit(String limit) => '上限 $limit';
  @override
  String tngLeft(String left, String limit) =>
      '离 $limit 还有 $left。不超过这个数，手续费全部退回。';
  @override
  String tngOver(String limit) => '超过 $limit，所以不退手续费。整个月都要算，包括前面的 $limit。';
  @override
  String get tngNoFeeYet => '这个月没有手续费。2027 年 1 月 1 日才开始。';
  @override
  String get tngFee => 'TNG 收的手续费';
  @override
  String tngRefund(String day) => '$day 或之前退回';
  @override
  String get tngCost => '你要付';
  @override
  String tngNotMarked(int n, String sum) =>
      '有 $n 晚共 $sum 的 QR 收入还没标明是不是 TNG，所以没算进来。打开那一晚，点摊位再选。';
  @override
  String get tngNotes =>
      '这是按你填的数字估算的。TNG 每笔付款分开四舍五入，所以可能差几分钱。这个应用没有从赚的钱里扣掉手续费。付到银行 QR 的钱不算在这里。';

  // Saving online (web version)
  @override
  String get onlineTitle => '在线保存';
  @override
  String get savesByItself => '每次改动都会自动在线保存';
  @override
  String get onlineWhy =>
      '你的记录只在这个浏览器里，一清除就没了。有了账号，每次改动都会自动在线保存，你也可以在别的手机或电脑上打开记录。';
  @override
  String get onlineCard => '你的记录只在这个浏览器里。点这里在线保存。';
  @override
  String get onlineChooseCard => '这里的记录和在线的不一样。点这里选择。';
  @override
  String get onlineSignInCard => '新的改动没有在线保存。点这里重新登录。';
  @override
  String get makeAccount => '注册账号';
  @override
  String get haveAccount => '我已有账号';
  @override
  String get signIn => '登录';
  @override
  String get accountName => '账号名';
  @override
  String get accountNameHelp => '你的手机号码，或任何你记得住的名字';
  @override
  String get accountNameShort => '至少 3 个字母或数字';
  @override
  String get newPassword => '新密码';
  @override
  String get passwordShort => '至少 8 个字母或数字';
  @override
  String get showPassword => '显示密码';
  @override
  String get forgotPassword => '忘记密码？';
  @override
  String get recoveryCode => '恢复码';
  @override
  String get recoveryCodeHelp => '你抄下来的 16 位字母和数字';
  @override
  String get setNewPassword => '设置新密码';
  @override
  String get writeCodeDown => '把这个码抄下来';
  @override
  String get writeCodeWhy => '忘记密码时，只有它能让你重新登录。它只显示一次，没有人能帮你找回。';
  @override
  String get copyCode => '复制恢复码';
  @override
  String get codeCopied => '已复制。';
  @override
  String get codeWritten => '我抄好了';
  @override
  String signedInAs(String name) => '已登录：$name';
  @override
  String get savedOnline => '已在线保存';
  @override
  String savedOnlineAt(String when) => '最近一次保存：$when';
  @override
  String get savingOnline => '正在保存…';
  @override
  String get notSavedYet => '还没有在线保存';
  @override
  String get noInternet => '现在没有网络。记录还在这个浏览器里，连上网后会自动在线保存。';
  @override
  String get tryAgain => '再试一次';
  @override
  String get noConnection => '连不上服务器。请检查网络再试。';
  @override
  String get wrongSignIn => '账号名或密码不对。';
  @override
  String get wrongCode => '账号名或恢复码不对。';
  @override
  String get nameTaken => '这个名字已经有人用了。换一个，或者如果是你的就直接登录。';
  @override
  String get tooManySignIns => '试太多次了。请等 15 分钟再试。';
  @override
  String get signedOutOnline => '你已被登出。重新登录才能继续在线保存。';
  @override
  String get onlineTooBig => '记录太多，无法在线保存。请改为备份成文件。';
  @override
  String get onlineTooNew => '在线记录来自更新的版本。请关闭这个网页再打开。';
  @override
  String get onlineDamaged => '在线记录无法读取。这里的记录没有改动。';
  @override
  String get onlineChanged => '处理时记录有变动。请再试一次。';
  @override
  String get chooseTitle => '你要用哪一份记录？';
  @override
  String get chooseWhy => '两个地方都改过。没选的那一份会在旧记录里保留 30 天。';
  @override
  String get copyHere => '这个浏览器里的';
  @override
  String get copyOnline => '在线的';
  @override
  String copyHas(int nights, int txs, int bills) =>
      '$nights 晚摆摊、$txs 笔交易、$bills 张账单';
  @override
  String get copyEmpty => '没有记录：已删除';
  @override
  String copyFrom(String when) => '保存于 $when';
  @override
  String get useThis => '用这一份';
  @override
  String get olderSaves => '旧记录';
  @override
  String get noOlderSaves => '还没有旧记录。';
  @override
  String goBackAsk(String when, String what) =>
      '回到 $when 的记录？里面有$what。现在的记录会保留在旧记录里。';
  @override
  String get goBack => '回到这一份';
  @override
  String get wentBack => '好了，已回到那一份。';
  @override
  String get signOut => '登出';
  @override
  String get signOutAsk => '会先在线保存你的记录，再从这个浏览器移除。重新登录就能看到。';
  @override
  String get signOutNotSaved => '还没有登出，因为最新的记录还没在线保存。请连上网络再试。';
  @override
  String get notMyAccount => '用别的账号';
  @override
  String notMyAccountAsk(String name) => '这会把 $name 的记录从这个浏览器移除。还没在线保存的改动会丢失。';
  @override
  String get removeHere => '从这个浏览器移除';
  @override
  String get deleteAccount => '删除在线账号';
  @override
  String get deleteAccountWhy => '删除账号和所有在线记录。这个浏览器里的记录会留下。';
  @override
  String get deleteAccountAsk => '删除你的在线账号？删了就不能恢复。';
  @override
  String get accountDeleted => '在线账号已删除。';
  @override
  String get photoOnlyInApp => '目前只有安卓应用能读取照片。在这里请自己输入。';
  @override
  String get backupWhyWeb => '备份文件保存你的全部记录：摆摊、QR 收款、收支和分账。就算有在线保存，也请在浏览器以外留一份。';
  @override
  String get deleteAllWhyWeb =>
      '从这个浏览器删除所有摆摊记录、QR 收款、交易、分账和摊位资料。如果已登录，所有在线记录也会一起删除。以后可能还要的话，请先备份成文件。';
  @override
  String get deleteAllAskWeb => '删除这里和在线的全部记录？删了就不能恢复。';
  @override
  List<String> get dataFactsWeb => const [
    // Keep in step with docs/privacy-policy.md.
    '你的记录保存在这个浏览器里。没有注册账号，就不会在线保存。',
    '有账号的话，我们在 Cloudflare 的服务器会保存一份。在应用里，只有登录你账号的人才能打开。',
    '我们不会出售或分享你的记录。',
    '结单在这个浏览器里读取，不会发送到任何地方。',
    '清除浏览器会删除里面的记录。在线的会留着，直到你删除。',
  ];
}
