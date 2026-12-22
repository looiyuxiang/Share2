/// Every word the app shows, in one place, in the same BM-English mix as the
/// old HTML app. A full BM version can be added later by swapping this file
/// for a localisation layer.
///
/// No line here may promise sellers more earnings: facts and working only.
abstract final class S {
  static const appName = 'Share2 Money';

  // Tabs
  static const tabStall = 'Stall';
  static const tabMoney = 'Money';
  static const tabAdd = 'Add';
  static const tabCalendar = 'Calendar';
  static const tabMe = 'Me';

  // Common
  static const save = 'Save';
  static const cancel = 'Cancel';
  static const delete = 'Delete';
  static const edit = 'Edit';
  static const more = 'More details';
  static const less = 'Fewer details';
  static const enterAmount = 'Enter an amount';
  static const amountHint = 'Type an amount like 12.50';
  static const moreThanZero = 'Enter more than RM0.00';
  static const enterNumber = 'Enter a whole number';
  static const somethingWrong = 'Something went wrong. Please try again.';

  // Stall: setup
  static const stallTitle = 'Tonight';
  static const stallEmpty = 'Untung or rugi every night';
  static const stallEmptyHint =
      'Tell us about your stall once. Then each night: start, pack up, '
      'and see if it was untung or rugi.';
  static const setUpStall = 'Set up my stall';
  static const trySample = 'or try a sample stall';
  static const setupTitle = 'Your stall';
  static const stallNameLabel = 'Stall name';
  static const productLabel = 'What do you sell?';
  static const productHint = 'For example: matcha, burger, kuih';
  static const placesTitle = 'Where you sell';
  static const placesHint =
      'Add each pasar malam and its stall fee. You can change these later.';
  static const placeName = 'Place';
  static const stallFee = 'Stall fee';
  static const addPlace = 'Add another place';
  static const removePlace = 'Remove place';
  static const needStallName = 'Give your stall a name';

  // Jadual (weekly schedule)
  static const editStallHint = 'Places, fees, jadual and closing reminder';
  static const jadualDays = 'Which days? (jadual)';
  static const closesAt = 'Closes at';
  static const setClosing = 'Set closing time';
  static const clearClosing = 'No closing time';
  static const closingReminder = 'Remind me to kira before closing';
  static const closingReminderHelp =
      '30 minutes before each closing time on your jadual days. Only on '
      'this phone.';
  static const closingReminderNeedsJadual =
      'Pick the days and closing time of a place first.';
  static const reminderOff =
      'Notifications are off for Share2 Money. Turn them on in your phone '
      'settings to get reminders.';
  static const reminderTitle = 'Dah nak tutup?';
  static String reminderBody(List<String> places) =>
      '${places.join(' and ')} closes in 30 minutes. Count the cash box and '
      'pack up in Share2 Money to see untung or rugi.';
  static const reminderChannel = 'Closing time';
  static const reminderChannelHelp =
      'A reminder before your pasar closes, on your jadual days';
  static String tonightOnJadual(String places) => 'Malam ni: $places';
  static String closesAtText(String time) => 'tutup $time';

  // Stall: tonight
  static const readyTonight = 'Ready to sell tonight?';
  static const startSelling = 'Start selling';
  static const packUp = 'Pack up';
  static const anotherStall = 'Another stall tonight';
  static String sellingAt(String place, String time) =>
      place.isEmpty ? 'Selling since $time' : 'Selling at $place since $time';
  static const startedYesterday = 'Started on an earlier night';
  static const tapForWorking = 'Tap to see the full working';
  static const lastNights = 'Last nights';
  static const noNightsYet = 'Your nights show here after you pack up.';
  static const report = 'Report';
  static const reportHint = 'Best spots, trend and stock in use';
  static const boughtStock = 'Bought stock';
  static const boughtStockHint = 'Share a bulk buy across the nights it lasts';
  static String paymentsToCheck(int n) =>
      '$n payment${n == 1 ? '' : 's'} to check';
  static const paymentsToCheckHint =
      'Business or personal? Checking them keeps untung right.';
  static const clearSample = 'Clear the sample stall';
  static const sampleCleared = 'Sample stall cleared';
  static const sampleLoaded = 'Sample stall added. Clear it any time.';
  static const sampleNote = 'You are looking at a sample stall.';

  // Start sheet
  static const startTitle = 'Start selling';
  static const wherePlace = 'Where are you selling?';
  static const noPlace = 'Somewhere else';
  static const floatStart = 'Cash in the box now (float)';
  static const floatStartHelp = 'Count the cash before your first sale.';
  static const runBy = 'Who is running it?';
  static const runByHint = 'Leave empty if it is you';
  static const selamatBerniaga =
      'Selamat berniaga! Come back here when you pack up.';

  // Pack up sheet
  static const packUpTitle = 'Pack up';
  static const editStallTitle = 'Fix this stall';
  static const floatEnd = 'Cash in the box now';
  static const floatEndHelp = 'Count everything, including the float.';
  static const soldLabel = 'Number sold';
  static const soldHelp = 'Optional. Lets you see price and profit per item.';
  static const cashForSupplies = 'Cash paid for supplies tonight';
  static const cashForSuppliesHelp = 'Ice, gas and so on, paid from the box.';
  static const cashTaken = 'Cash you took for yourself';
  static const cashTakenHelp = 'It was a sale, so it counts as sales.';
  static const deleteStall = 'Delete this stall';
  static const deleteStallAsk = 'Delete this stall and its numbers?';

  // Night detail
  static const nightTitle = 'Night';
  static const notSelling = 'Not selling this night';
  static const notSellingHelp =
      'Hides the stall numbers from untung and rugi but keeps them. '
      'Costs paid by QR still count.';
  static const restDay = 'Rest day';
  static const whyRest = 'Why? (optional)';
  static const hujan = 'Hujan';
  static const takBuka = 'Tak buka';
  static const restHujan = 'Rest day: hujan';
  static const restTakBuka = 'Rest day: tak buka';
  static const addMissedNight = 'Add a stall for this night';
  static const addMissedNightHelp =
      'Forgot to start? Add it now with the cash you counted.';
  static const cashSalesLabel = 'Cash sales';
  static const qrSalesLabel = 'QR sales';
  static const salesLabel = 'Sales';
  static const costsLabel = 'Costs';
  static const stallFees = 'Stall fees';
  static const suppliesCash = 'Supplies paid in cash';
  static const qrOut = 'Paid by QR';
  static const stockUsed = 'Stock used';
  static const otherCosts = 'Other costs';
  static const splitBySold = 'QR money and shared costs split by number sold';
  static const splitByCash = 'QR money and shared costs split by cash sales';
  static const qrPayments = 'QR payments';
  static const qrToCheck = 'To check';
  static const qrChecked = 'Checked';
  static const qrHow =
      'Business payments count in that night\'s untung. Personal ones stay '
      'out of the stall and show in Money.';
  static const noQr =
      'No QR payments yet. They come from e-wallet or bank statements you '
      'upload in Money, or add one here.';
  static const allChecked = 'All checked.';
  static const addQr = 'Add a QR payment';
  static const customerPaid = 'Customer paid me';
  static const iPaid = 'I paid';
  static const whatForOptional = 'What for? (optional)';
  static const time = 'Time';
  static const markBusiness = 'Business';
  static const markPersonal = 'Personal';
  static const guessedBusiness = 'Counted as business (guessed)';
  static const deleteQr = 'Delete this payment';
  static const fromStatement = 'from a statement';
  static String maybeSame(String what) =>
      'Looks like a payment you already have: $what. Add it anyway?';
  static const addAnyway = 'Add anyway';
  static const business = 'Business';
  static const personal = 'Personal';
  static const nothingThisNight = 'Nothing saved for this night.';

  // Bought stock
  static const stockTitle = 'Bought stock';
  static const stockName = 'What did you buy?';
  static const stockNameHint = 'For example: matcha powder 1kg';
  static const stockCost = 'Total cost';
  static const stockNights = 'How many nights will it last?';
  static const stockBoughtOn = 'Bought on';
  static String stockPreview(String per, String cost, int nights) =>
      '$per a night = $cost ÷ $nights nights';
  static const stockSaved = 'Saved. The cost is shared across those nights.';

  // Report
  static const reportTitle = 'Report';
  static const bestSpots = 'Best spots';
  static const bestSpotsSub = 'average profit a night';
  static const bestSpotsHow =
      'Average = total profit at that place ÷ nights there.';
  static const bestSpotsEmpty =
      'Pick a place when you start selling, and your spots show here.';
  static const noPlaceSet = 'No place set';
  static String nightsCount(int n) => '$n night${n == 1 ? '' : 's'}';
  static String soldPerNight(int n) => '$n sold a night';
  static const trend = 'Trend';
  static const trendSub = 'last 4 weeks';
  static const trendEmpty =
      'After about 8 weeks of selling, this shows if sales went up or down.';
  static const stockInUse = 'Stock in use';
  static const stockInUseEmpty =
      'Bought something in bulk? Add it and the cost is shared across the '
      'nights it lasts.';
  static String stockUsedOf(int used, int nights) => 'used $used of $nights';

  // Money
  static const moneyTitle = 'This month';
  static const moneyEmptyTitle = "Let's see where your money goes";
  static const moneyEmptyHint =
      'Start small. Add today\'s spending by hand, or upload one bank '
      'statement.';
  static const addByHand = 'Add spending by hand';
  static const trySampleMoney = 'or try with sample statements';
  static const sampleMoneyLoaded =
      'Loaded 3 months of sample Maybank and TNG eWallet statements';
  static const sampleMoneyBanner = 'You are looking at sample statements.';
  static const clearSampleMoney = 'Clear sample';
  static const netFlow = 'Net flow';
  static const moneyIn = 'Money in';
  static const moneyOut = 'Money out';
  static String netWorking(String net, String inn, String out) =>
      'Net $net = in $inn − out $out';
  static const topUpsNote =
      'Top-ups, rows you left out and stall payments are not counted.';
  static const whereItWent = 'Where it went';
  static String percentWorking(String total) =>
      '% = category ÷ total spent $total';
  static const noSpendingMonth = 'No spending this month.';
  static const recent = 'Recent';
  static const seeAll = 'See all';
  static const nothingYet = 'Nothing here yet.';
  static const allTransactions = 'All transactions';
  static const theNumbers = 'The numbers';
  static const theNumbersHint = 'Facts from this month, with the working.';
  static const noMoneyData =
      'Add spending or upload a statement first, then the numbers show here.';
  static const searchTx = 'Search Shopee, GrabFood, Maybank…';
  static String txCount(int n, String inn, String out) =>
      '$n transaction${n == 1 ? '' : 's'} · in $inn · out $out';
  static const tapTxHint =
      'Tap one to change its category or leave it out of totals.';
  static const noMatches = 'No matches.';
  static const category = 'Category';
  static const leaveOut = 'Leave out of totals';
  static const leaveOutHint =
      'For example moving money between your own accounts.';
  static const leftOut = 'left out';
  static const deleteTx = 'Delete transaction';
  static const deleteTxAsk = 'Delete this transaction?';
  static const whatFor = 'What for?';
  static const whatForHint = 'Nasi lemak, Grab, petrol…';
  static const date = 'Date';
  static const amount = 'Amount';
  static const enterWhatFor = 'Write what it was for';
  static const savedTx = 'Saved';

  // Upload statement
  static const uploadTitle = 'Upload statement';
  static const whichBank = 'Which bank or e-wallet?';
  static const chooseStatement = 'Choose your statement';
  static const chooseStatementHint = 'PDF from online banking, or a CSV export';
  static const statementPrivate =
      'Your statement is read on this phone. Nothing is sent anywhere.';
  static String reading(String name) => 'Reading $name…';
  static const pdfLocked =
      'This PDF is locked. Enter its password (often your IC number or date '
      'of birth).';
  static const pdfWrongPassword = 'That password did not work. Try again.';
  static const password = 'Password';
  static const unlock = 'Unlock and read';
  static const passwordNotSaved =
      'The password is used once to open the file and is not saved.';
  static const pdfScanned =
      'This PDF looks like a scanned picture. Take a photo of the statement '
      'instead (Use a photo of a statement), or try a CSV export.';
  static const noRowsFound =
      'No transactions found in this file. Try a CSV export from your bank.';
  static const wrongFileType = 'Please choose a PDF or CSV file.';
  static const couldNotRead = 'Could not read this file.';
  static String foundRows(int n) => 'Found $n transaction${n == 1 ? '' : 's'}';
  static String alreadyAdded(int n) => '$n already added (unticked)';
  static const untickWrong = 'Untick anything that looks wrong.';
  static const already = 'already added';
  static String addRows(int n) => 'Add $n transaction${n == 1 ? '' : 's'}';
  static String addedRows(int n) => 'Added $n transaction${n == 1 ? '' : 's'}';
  static String qrFromStatement(int made, int matched) =>
      '. Stall QR: $made new'
      '${matched > 0 ? ', $matched already there (counted once)' : ''}.';
  static const stallQrTag = 'stall QR';
  static const sameQrTag = 'same as a QR payment you have';
  static const stallLabel = 'Stall';
  static const yourStatements = 'Your statements';
  static String bankRange(int n, String from, String to) =>
      '$n transaction${n == 1 ? '' : 's'} · $from – $to';
  static const remove = 'Remove';
  static String removeBankAsk(String bank) =>
      'Remove all uploaded $bank transactions?';

  // Money calendar
  static const greenDays = 'Green';
  static const orangeDays = 'Orange';
  static const redDays = 'Red';
  static String days(int n) => '$n day${n == 1 ? '' : 's'}';
  static String greenMeans(String threshold) =>
      'Salary or income of $threshold or more came in';
  static String orangeMeans(String limit) => 'Normal: spent up to $limit';
  static String redMeans(String limit) => 'Spent more than $limit';
  static String limitIs(String limit, String how) =>
      'Daily limit $limit = $how.';
  static const fixedNotCounted = "Rent and bills don't count toward the limit.";
  static const moneyLegend =
      '\$ salary day · • normal · ! over the limit · tap a day';
  static const change = 'Change';
  static const noTxDay = 'No transactions on this day.';
  static const salaryDay = 'Salary day.';
  static String overBy(String over, String spent, String limit) =>
      'Over your limit by $over = $spent − $limit.';
  static String toSpare(String spare, String limit, String spent) =>
      'Within your limit, $spare to spare = $limit − $spent.';
  static const noDailySpending = 'No daily spending.';
  static String fixedLeftOut(String fixed) =>
      ' Fixed bills of $fixed are not counted.';
  static const close = 'Close';

  // Money settings
  static const moneySettings = 'Calendar colours';
  static const moneySettingsHint = 'Daily spending limit and salary days';
  static const ownLimit = 'Daily spending limit · red above this';
  static String ownLimitHint(String now, String how) =>
      'Now $now = $how. Leave empty for auto.';
  static const salaryThreshold = 'Green when income of at least';

  // Calendar
  static const calendarTitle = 'Calendar';
  static const calendarStall = 'Stall';
  static const calendarMoney = 'Money';
  static const calendarEmptyHint = 'Your nights and spending show here by day.';
  static const calendarStallEmpty =
      'Your untung and rugi nights show here once you start selling.';
  static const calendarLegend =
      '+ untung · − rugi · – rest day · • on your jadual · tap a day';
  static const prevMonth = 'Previous month';
  static const nextMonth = 'Next month';
  static const monthConclusion = 'Month conclusion';
  static const stallMadeMoney = 'Your stall made money this month';
  static const stallLostMoney = 'Your stall lost money this month';
  static const stallBrokeEven = 'Your stall broke even this month';
  static const profitLabel = 'Profit';
  static const perNight = 'Per night';
  static const fullBreakdown = 'Full breakdown';
  static const soldItems = 'Sold';
  static const avgPrice = 'Avg price';
  static const costEach = 'Cost each';
  static const profitEach = 'Profit each';
  static const bestNight = 'Best night';
  static const worstNight = 'Worst night';
  static const beforeYourTime =
      'Profit is before paying yourself for your time.';
  static const noNightsInMonth = 'No nights this month.';

  // Me
  static const meTitle = 'Me';
  static const meEmptyHint = 'Your name and stall details go here.';
  static const editStall = 'Stall details';

  // + sheet
  static const addTitle = 'What do you want to add?';
  static const addStartSelling = 'Start selling';
  static const addDoneTonight = 'Done for tonight';
  static const addQrPayment = 'Add QR payment';
  static const addBoughtStock = 'Bought stock';
  static const addSpending = 'Add spending';
  static const addStatement = 'Upload statement';
  static const addSplitBill = 'Split a bill';
  static const loadError =
      'Could not read your records. Close the app and open it again.';
  static const comingSoon = 'Belum siap: coming in a later update.';
  static const setUpFirst = 'Set up your stall first, on the Stall tab.';

  // Split bill
  static const me = 'Me';
  static const splitTitle = 'Split a bill';
  static const splitNew = 'Split a new bill';
  static const trySampleReceipt = 'Try the sample receipt';
  static const sampleReceipt = 'Sample receipt';
  static const billTitleLabel = 'What was it?';
  static const billTitleHint = 'Shop name, for example Restoran Ali';
  static const tappingFor = 'Tap what this person had';
  static const addFriend = 'Add a friend';
  static const friendName = 'Name';
  static const rename = 'Rename';
  static const noItems = 'No items yet. Add what is on the receipt.';
  static const addItem = 'Add item';
  static const editItem = 'Edit item';
  static const itemName = 'Item';
  static const itemPrice = 'Price of one';
  static const itemQty = 'How many';
  static const sharedDish = 'Shared dish, split equally';
  static const removeItem = 'Remove item';
  static const untapOne = 'Take one off';
  static String unitsLeft(int n) => n == 0 ? 'all taken' : '$n left';
  static String sharedBy(int n) =>
      n == 0 ? 'shared dish · tap to join' : 'shared by $n';
  static const chargesTitle = 'Service charge and SST';
  static const chargesAmounts = 'Printed amounts';
  static const chargesRates = 'Rates';
  static const serviceAmount = 'Service charge (RM)';
  static const sstAmount = 'SST (RM)';
  static const serviceRate = 'Service charge %';
  static const sstRate = 'SST %';
  static const receiptTotal = 'Total printed on the receipt';
  static const chargesHowAmounts = 'Shared by how much each person ate.';
  static const chargesHowRates =
      'Service charge on the food, then SST on food + service charge.';
  static const rateHint = 'Type a rate like 6 or 10';
  static const whoPaid = 'Who paid the bill?';
  static const sharesTitle = 'Shares';
  static const tapToSeeShares = 'Tap items to see each share.';
  static String notTappedYet(String items) => 'Not tapped yet: $items';
  static const everythingTapped = 'Every item is tapped.';
  static String receiptMatches(String total) =>
      'Receipt total $total matches the bill.';
  static String receiptDiffers(String printed, String bill) =>
      'Receipt total $printed, bill worked out $bill. '
      'Check prices, service charge and SST.';
  static const paidTheBill = 'Paid the bill';
  static String pays(String name) => 'Pays $name';
  static const roundingNote =
      'Rounding never costs the payer: they come out at most RM0.01 ahead.';
  static const saveBill = 'Save bill';
  static const tapAllFirst = 'Tap every item before saving.';
  static const startOver = 'Start over';
  static const billSaved = 'Bill saved';
  static String paidBack(int paid, int n) => '$paid of $n paid back';
  static String stillOwedTo(String amount, String name) =>
      '$amount still owed to $name';
  static const allSettled = 'All settled';
  static String whatTheyHad(String name) => 'What $name had';
  static String sendTo(String name) => 'Send to $name';
  static const sendToGroup = 'Send to group chat';
  static const copySummary = 'Copy summary';
  static const copied = 'Copied';
  static const noWhatsApp =
      'Could not open WhatsApp. The message is copied instead.';
  static const markPaid = 'Mark as paid';
  static const paid = 'Paid';
  static const deleteBill = 'Delete bill';
  static const deleteBillAsk = 'Delete this bill? This cannot be undone.';
  static String ownShare(String amount) => 'own share $amount';
  static const yourBills = 'Your bills';
  static const noBills =
      'No saved bills yet. Split a bill and save it, and it shows here.';
  static const searchBills = "Search a shop or a friend's name";
  static const filterAll = 'All';
  static const filterOwed = 'Still owed';
  static const filterPaid = 'All paid';
  static const noBillsMatch = 'No bills match.';
  static const friendsOweYou = 'Friends owe you';
  static const youOwe = 'You owe';
  static String acrossPeople(int n) =>
      'from $n share${n == 1 ? '' : 's'} not paid yet';
  static String acrossBills(int n) => 'on $n bill${n == 1 ? '' : 's'}';
  static String billLine(String date, String payer, int n) =>
      '$date · $payer paid · $n people';
  static const allPaidPill = 'All paid';
  static String paidPill(int paid, int n) => '$paid/$n paid';

  // App lock (step 6)
  static const appLock = 'App lock';
  static const appLockHint = 'Ask for a PIN when the app opens';
  static const lockWhy =
      'Ask for a PIN when the app opens or comes back after 2 minutes, so '
      'others using your phone can\'t see your money.';
  static const setPin = 'Set a PIN';
  static const changePin = 'Change PIN';
  static const turnOffLock = 'Turn off the lock';
  static const lockOn = 'The lock is on.';
  static const useFingerprint = 'Unlock with fingerprint too';
  static const fingerprintHint = 'The PIN always works as well.';
  static const noFingerprint =
      'This phone has no fingerprint set up, so only the PIN unlocks.';
  static const choosePin = 'Choose a PIN, 4 to 6 numbers';
  static const repeatPin = 'Type the same PIN again';
  static const pinsDiffer = 'The two PINs were different. Start again.';
  static const pinLength = 'A PIN is 4 to 6 numbers.';
  static const pinSaved = 'PIN saved. The app now asks for it.';
  static const lockOff = 'The lock is off.';
  static const enterPin = 'Enter your PIN';
  static const enterOldPin = 'Enter your PIN first';
  static const wrongPin = 'Wrong PIN.';
  static String waitToTry(int seconds) =>
      'Too many wrong tries. Try again in $seconds seconds.';
  static const unlockReason = 'Unlock Share2 Money';
  static const unlockFingerprint = 'Use fingerprint';
  static const forgotPinTitle = 'Forgot your PIN?';
  static const forgotPin =
      'There is no way around it, to keep your money '
      'private. Clear the app\'s storage in your phone\'s Settings, then '
      'restore your latest backup.';
  static const ok = 'OK';

  // Backup and export (step 6)
  static const backupTitle = 'Backup and export';
  static const backupHint = 'Keep a copy of your records off this phone';
  static const backupWhy =
      'Your records are only on this phone. A backup file keeps all of them: '
      'stall nights, QR payments, money and split bills. Save it to Google '
      'Drive or send it to yourself, so a lost phone doesn\'t lose them.';
  static const makeBackup = 'Make a backup';
  static const restoreBackup = 'Restore from a backup';
  static String lastBackup(String when) => 'Last backup: $when';
  static const noBackupYet = 'No backup yet.';
  static const backupSaved = 'Backup saved.';
  static const exportCsv = 'Export for Excel (CSV)';
  static const exportTxs = 'Transactions';
  static const exportNights = 'Stall nights';
  static const exportSaved = 'Saved.';
  static const saveFailed = 'Could not save the file. Try again.';
  static String restoreAsk(String made, int txs, int nights, int bills) =>
      'Restore the backup made $made? It has $txs transaction'
      '${txs == 1 ? '' : 's'}, $nights stall night${nights == 1 ? '' : 's'} '
      'and $bills bill${bills == 1 ? '' : 's'}. Everything now in the app is '
      'replaced by it.';
  static const restore = 'Restore';
  static const restored = 'Backup restored.';
  static const notBackup = 'That file is not a Share2 Money backup.';
  static const backupTooNew =
      'That backup was made by a newer version of the app. Update the app '
      'first.';
  static const backupDamaged =
      'That backup file is damaged, so nothing was changed.';

  // My QR picture, theme, your data
  static const myQr = 'Show my QR';
  static const myQrHint = 'Your DuitNow / TNG QR, for customers to scan';
  static const myQrTitle = 'My QR';
  static const scanToPay = 'Scan to pay with DuitNow or Touch \'n Go';
  static const noQrYet = 'No QR picture yet';
  static const noQrHint =
      'Add a picture of your DuitNow or TNG QR, from your gallery or a '
      'screenshot. Then show it to customers from here.';
  static const addQrPicture = 'Add QR picture';
  static const changeQrPicture = 'Change picture';
  static const removeQrPicture = 'Remove picture';
  static const removeQrAsk = 'Remove your QR picture from the app?';
  static const qrSaved = 'QR picture saved.';
  static const qrRemoved = 'QR picture removed.';
  static const notAPicture = 'That file is not a picture the app can read.';
  static const pictureBroken = 'This picture can\'t be shown. Add it again.';
  static const qrCheckNote =
      'Check it once: scan it with another phone before your first night.';

  static const themeTitle = 'Theme';
  static const themeSystem = 'Same as phone';
  static const themeLight = 'Light';
  static const themeDark = 'Dark';

  static const yourData = 'Your data';
  static const yourDataHint = 'Where your records are, delete them all';
  static const dataFacts = [
    // PLACEHOLDER: update when Crashlytics is turned on (crash reports leave
    // the phone then). Keep in step with docs/privacy-policy.md.
    'Your records stay on this phone. The app has no account and sends '
        'none of your records anywhere.',
    'Statements and pictures are read on this phone.',
    'A backup goes only where you save it.',
    'Uninstalling the app deletes every record on this phone.',
  ];
  static const privacyPolicy = 'Privacy policy';
  static const deleteAll = 'Delete all records';
  static const deleteAllWhy =
      'Deletes every stall night, QR payment, transaction, split bill and '
      'your stall setup from this phone. The app lock stays. Make a backup '
      'first if you may want them back.';
  static const deleteAllAsk =
      'Delete every record on this phone? This can\'t be undone.';
  static const deleteEverything = 'Delete everything';
  static const allDeleted = 'Every record is deleted.';

  // Reading photos on the phone
  static const readingPhoto = 'Reading the photo…';
  static const photoFailed =
      'Couldn\'t read that photo. Try again, or type it in.';
  static const scanReceipt = 'Scan the receipt';
  static const receiptFromGallery = 'Pick a receipt photo';
  static const noItemsFound =
      'No items found in that photo. Try again with the whole receipt flat '
      'and in good light, or type the items.';
  static const scannedTitle = 'Read from your photo';
  static const scannedCheck =
      'Check each item and price against the receipt. Tap an item to fix '
      'it, or add one that was missed.';
  static String itemsVsSubtotal(String items, String sub) =>
      'Items add up to $items, but the receipt\'s subtotal is $sub: an item '
      'may be missing or misread.';
  static String roundingLeftOut(String r, String total) =>
      'The receipt\'s rounding ($r) is left out, so the bill is $total.';
  static String notReadRows(int n) => 'Not read as items ($n)';

  // TNG screenshots
  static const addScreenshots = 'Add TNG screenshots';
  static const screenshotsTitle = 'TNG screenshots';
  static const screenshotsWhy =
      'Take screenshots of your Touch \'n Go eWallet transaction history, '
      'with the dates showing, then pick them here. The app reads them on '
      'this phone and shows what it found before adding anything.';
  static const pickScreenshots = 'Pick screenshots';
  static const pickMoreScreenshots = 'Pick more screenshots';
  static const noPaymentsFound =
      'No payments found. Pick screenshots of the transaction history page, '
      'with the dates showing.';
  static String foundPayments(int n) => 'Found $n payment${n == 1 ? '' : 's'}';
  static String alreadyHaveQr(int n) =>
      '$n look${n == 1 ? 's' : ''} like payments you already have '
      '(unticked)';
  static String leftOutPayments(int n) =>
      '$n left out: failed, cancelled, or no date on the screenshot';
  static const foundCheck =
      'Untick any that look wrong. You decide business or personal on the '
      'QR payments screen.';
  static const looksBusiness = 'looks like business';
  static const looksPersonal = 'looks personal';
  static const notSure = 'not sure';
  static String addPayments(int n) => 'Add $n payment${n == 1 ? '' : 's'}';
  static String addedQr(int n) =>
      'Added $n QR payment${n == 1 ? '' : 's'}. Check them under QR payments.';

  static const renameOrRemove = 'rename or remove';
  static const holdToRename = 'Hold a name to rename or remove it.';

  // Statement photos
  static const statementPhoto = 'Use a photo of a statement';
  static const takePhoto = 'Take a photo';
  static const fromGallery = 'Pick from gallery';
  static const noRowsInPhoto =
      'No transactions found in that photo. Take it flat, in good light, '
      'with the dates and amounts showing.';

  // Money words
  static const untung = 'Untung';
  static const rugi = 'Rugi';
}
