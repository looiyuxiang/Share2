import '../money/categories.dart';

/// Every word the app shows, in English. This class is also the list of what
/// each language must have: Bahasa Melayu (strings_ms.dart) and Chinese
/// (strings_zh.dart) implement it, so a missing line doesn't compile.
///
/// Full English only: no BM words mixed in, except names of food and places.
/// No line here may promise sellers more earnings: facts and working only.
class WordsEn {
  const WordsEn();

  String get appName => 'Share2 Money';

  // Tabs
  String get tabStall => 'Stall';
  String get tabMoney => 'Money';
  String get tabAdd => 'Add';
  String get tabCalendar => 'Calendar';
  String get tabMe => 'Me';

  // Common
  String get save => 'Save';
  String get cancel => 'Cancel';
  String get delete => 'Delete';
  String get edit => 'Edit';
  String get enterAmount => 'Enter an amount';
  String get amountHint => 'Type an amount like 12.50';
  String get moreThanZero => 'Enter more than RM0.00';
  String get enterNumber => 'Enter a whole number';
  String get somethingWrong => 'Something went wrong. Please try again.';

  // Stall: setup
  String get stallTitle => 'Tonight';
  String get stallEmpty => 'Profit or loss every night';
  String get stallEmptyHint =>
      'Tell us about your stall once. Then each night: start, pack up, '
      'and see your profit or loss.';
  String get setUpStall => 'Set up my stall';
  String get trySample => 'or try a sample stall';
  String get setupTitle => 'Your stall';
  String get stallNameLabel => 'Stall name';
  String get productLabel => 'What do you sell?';
  String get productHint => 'For example: matcha, burger, cakes';
  String get placesTitle => 'Where you sell';
  String get placesHint =>
      'Add each night market and its stall fee for one night. Pay by the '
      'month or year? Divide it by your nights.';
  String get placeName => 'Place';
  String get stallFee => 'Stall fee for one night';
  String get addPlace => 'Add another place';
  String get removePlace => 'Remove place';
  String get needStallName => 'Give your stall a name';

  // Weekly schedule
  String get editStallHint => 'Places, fees, days and closing reminder';
  String get jadualDays => 'Which days do you sell here?';
  String get closesAt => 'Closes at';
  String get setClosing => 'Set closing time';
  String get clearClosing => 'No closing time';
  String get closingReminder => 'Remind me to count up before closing';
  String get closingReminderHelp =>
      '30 minutes before each closing time on your selling days. Only on '
      'this phone.';
  String get closingReminderNeedsJadual =>
      'Pick the days and closing time of a place first.';
  String get onTimeAsk => 'Ring on time?';
  String get onTimeWhy =>
      'Android may ring this reminder up to 1 hour late, after you close. To ring on time, turn on the switch for Share2 Money on the next page.';
  String get notNow => 'Not now';
  String get openSettings => 'Open settings';
  String get reminderOff =>
      'Notifications are off for Share2 Money. Turn them on in your phone '
      'settings to get reminders.';
  String get reminderTitle => 'Closing soon';
  String reminderBody(List<String> places) =>
      '${places.join(' and ')} closes in 30 minutes. Count the cash box and '
      'pack up in Share2 Money to see your profit or loss.';
  String get reminderChannel => 'Closing time';
  String get reminderChannelHelp =>
      'A reminder before your market closes, on your selling days';
  String tonightOnJadual(String places) => 'Tonight: $places';
  String closesAtText(String time) => 'closes $time';
  List<String> get weekdayShort => const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  List<String> get weekdayLong => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // Stall: tonight
  String get readyTonight => 'Ready to sell tonight?';
  String get startSelling => 'Start selling';
  String get packUp => 'Pack up';
  String get anotherStall => 'Another stall tonight';
  String sellingAt(String place, String time) =>
      place.isEmpty ? 'Selling since $time' : 'Selling at $place since $time';
  String get startedYesterday => 'Started on an earlier night';
  String get tapForWorking => 'Tap to see the full working';
  String get lastNights => 'Last nights';
  String get noNightsYet => 'Your nights show here after you pack up.';
  String get report => 'Report';
  String get reportHint => 'Best spots, trend and stock in use';
  String get boughtStock => 'Bought stock';
  String get boughtStockHint => 'Share a bulk buy across the nights it lasts';
  String paymentsToCheck(int n) => '$n payment${n == 1 ? '' : 's'} to check';
  String get clearSample => 'Clear the sample stall';
  String get sampleNote => 'You are looking at a sample stall.';

  // Start selling
  String get wherePlace => 'Where are you selling?';
  String get noPlace => 'Somewhere else';
  String get floatStart => 'Starting cash';
  String get floatStartHelp => 'Count the cash before your first sale.';
  String get runBy => 'Who is running it?';
  String get runByHint => 'Leave empty if it is you';

  // Fix a stall
  String get editStallTitle => 'Fix this stall';
  String get floatEnd => 'Cash in the box now';
  String get floatEndHelp => 'Count everything, with the starting cash.';
  String get soldLabel => 'Number sold';
  String get soldHelp => 'Optional. Lets you see price and profit per item.';
  String get cashForSupplies => 'Paid from the box tonight';
  String get cashForSuppliesHelp => 'Ice, gas and so on.';
  String get cashTaken => 'Cash you took for yourself';
  String get cashTakenHelp => 'It was a sale, so it counts as sales.';
  String get deleteStall => 'Delete this stall';
  String get deleteStallAsk => 'Delete this stall and its numbers?';

  // Easy stall night: one question on each screen
  String get back => 'Back';
  String get next => 'Next';
  String get done => 'Done';
  String get fix => 'Fix';
  String get numberPoint => 'Point';
  String lastNightOut(String day, String result) =>
      'Last night out: $day, $result';
  String feeLine(String fee) => 'Stall fee $fee';
  String get newPlace => 'New place';
  String startWith(String amount) => '$amount to start';
  String get floatSame => 'Cash in the box, same as last time';
  String get floatSet => 'Cash in the box';
  String get floatAsk => 'Starting cash?';
  String get stallMore => 'Nights, report and stock';
  String get whichStall => 'Which stall?';
  String packUpStep(int n) => 'Pack up, $n of 4';
  String cashAskHelp(String start) =>
      'Count everything, with your starting $start.';
  String cashLow(String start) =>
      'This is less than your starting $start. Did you count everything?';
  String get qrAsk => 'QR money tonight?';
  String get qrAskHelp => 'Look at the total in your e-wallet or bank app.';
  String qrAskHave(int n, String sum) =>
      'You already added $n payment${n == 1 ? '' : 's'}, $sum. Type the total for the whole night, with ${n == 1 ? 'it' : 'them'} inside.';
  String qrAskAgain(String sum) =>
      'You typed $sum for this night before. Type the total for all your stalls.';
  String qrTooLow(String sum) =>
      'You already added $sum of QR payments, so the total can\'t be less.';
  String get noQrTonight => 'No QR tonight';
  String get paidAsk => 'Paid for anything from the box?';
  String get paidAskHelp => 'Ice, gas, plastic bags. It is counted as a cost.';
  String get paidAskHelpFee => 'Ice, gas, helper. Not the stall fee.';
  String feeFromBox(String fee) => 'Stall fee $fee was paid from the box';
  String get nothingPaid => 'Nothing paid';
  String get goodsAsk => 'What did tonight\'s goods cost?';
  String get goodsAskHelp =>
      'Chicken, rice, cups, or the goods you sold. Leave out what you paid from the box.';
  String goodsStock(String sum) =>
      'Your bought stock ($sum tonight) is already counted.';
  String goodsLast(String sum) => 'Last time: $sum.';
  String get noGoods => 'Nothing to add';
  String get seeResult => 'See result';
  String tonightIs(bool loss) => loss ? 'Loss tonight' : 'Profit tonight';
  String resultIs(String word) => '$word = sales − costs';
  String get nightSaved => 'Saved. It is in your calendar too.';
  String get addDetails => 'Add number sold or other details';
  String get qrTotalLabel => 'QR money in, whole night';
  String get qrTotalHelp => 'All your stalls together.';
  String qrUsesTotal(String total, String sum, int n) =>
      'QR $total = the total you typed. The $n payment${n == 1 ? '' : 's'} below ($sum) ${n == 1 ? 'is' : 'are'} already in it, so not added again.';
  String qrUsesPayments(String total, String sum, int n) =>
      'QR $sum = the $n payment${n == 1 ? '' : 's'} below. That is more than the total you typed ($total), so your total is not used.';
  String inTotalAsk(String total) =>
      'You typed a QR total of $total for this night. Is this payment already in it?';
  String get inTotalYes => 'Already in it';
  String get inTotalNo => 'Add on top';

  // Night detail
  String get nightTitle => 'Night';
  String get notSelling => 'Not selling this night';
  String get notSellingHelp =>
      'Hides the stall numbers from profit and loss but keeps them. '
      'Costs paid by QR still count.';
  String get restDay => 'Rest day';
  String get whyRest => 'Why? (optional)';
  String get hujan => 'Rain';
  String get takBuka => 'Market closed';
  String get restHujan => 'Rest day: rain';
  String get restTakBuka => 'Rest day: market closed';
  String get addMissedNight => 'Add a stall for this night';
  String get addMissedNightHelp =>
      'Forgot to start? Add it now with the cash you counted.';
  String get cashSalesLabel => 'Cash sales';
  String get qrSalesLabel => 'QR sales';
  String get salesLabel => 'Sales';
  String get costsLabel => 'Costs';
  String get stallFees => 'Stall fees';
  String get suppliesCash => 'Paid from the box';
  String get goodsCost => 'Cost of goods';
  String get qrOut => 'Paid by QR';
  String get stockUsed => 'Stock used';
  String get otherCosts => 'Other costs';
  String get splitBySold => 'QR money and shared costs split by number sold';
  String get splitByCash => 'QR money and shared costs split by cash sales';
  String get qrPayments => 'QR payments';
  String get qrToCheck => 'To check';
  String get qrChecked => 'Checked';
  String get qrHow =>
      'Business payments count in that night\'s profit. Personal ones stay '
      'out of the stall and show in Money.';
  String get noQr =>
      'No QR payments yet. They come from e-wallet or bank statements you '
      'upload in Money, or add one here.';
  String get allChecked => 'All checked.';
  String get addQr => 'Add a QR payment';
  String get customerPaid => 'Customer paid me';
  String get iPaid => 'I paid';
  String get whatForOptional => 'What for? (optional)';
  String get time => 'Time';
  String get markBusiness => 'Business';
  String get markPersonal => 'Personal';
  String get guessedBusiness => 'Counted as business (guessed)';
  String get deleteQr => 'Delete this payment';
  String get deleteQrAsk => 'Delete this payment?';
  String get fromStatement => 'from a statement';
  String maybeSame(String what) =>
      'Looks like a payment you already have: $what. Add it anyway?';
  String get addAnyway => 'Add anyway';
  String get business => 'Business';
  String get personal => 'Personal';
  String get nothingThisNight => 'Nothing saved for this night.';

  // Bought stock
  String get stockTitle => 'Bought stock';
  String get stockName => 'What did you buy?';
  String get stockNameHint => 'For example: matcha powder 1kg';
  String get stockCost => 'Total cost';
  String get stockNights => 'How many nights will it last?';
  String get stockBoughtOn => 'Bought on';
  String stockPreview(String per, String cost, int nights) =>
      '$per a night = $cost ÷ $nights nights';
  String get stockSaved => 'Saved. The cost is shared across those nights.';

  // Report
  String get reportTitle => 'Report';
  String get bestSpots => 'Best spots';
  String get bestSpotsSub => 'average profit a night';
  String get bestSpotsHow =>
      'Average = total profit at that place ÷ nights there.';
  String get bestSpotsEmpty =>
      'Pick a place when you start selling, and your spots show here.';
  String get noPlaceSet => 'No place set';
  String nightsCount(int n) => '$n night${n == 1 ? '' : 's'}';
  String soldPerNight(int n) => '$n sold a night';
  String get trend => 'Trend';
  String get trendSub => 'last 4 weeks';
  String get trendEmpty =>
      'After about 8 weeks of selling, this shows if sales went up or down.';
  String get stockInUse => 'Stock in use';
  String get stockInUseEmpty =>
      'Bought something in bulk? Add it and the cost is shared across the '
      'nights it lasts.';
  String stockUsedOf(int used, int nights) => 'used $used of $nights';

  // Money
  String get moneyTitle => 'This month';
  String get moneyEmptyTitle => "Let's see where your money goes";
  String get moneyEmptyHint =>
      'Start small. Add today\'s spending by hand, or upload one bank '
      'statement.';
  String get trySampleMoney => 'or try with sample statements';
  String get sampleMoneyLoaded =>
      'Loaded 3 months of sample Maybank and TNG eWallet statements';
  String get sampleMoneyBanner => 'You are looking at sample statements.';
  String get clearSampleMoney => 'Clear sample';
  String get spent => 'Spent';
  String get moneyMore => 'Where it went, statements';
  String get spendAsk => 'How much?';
  String get spendAskHelp => 'Your own spending, not the stall\'s.';
  String spendWhat(String amount) => 'What was the $amount for?';
  String incomeWhat(String amount) => 'Where is the $amount from?';
  String oneTapSaves(String day) => 'One tap saves it for $day.';
  String get addNote => 'Add a note';
  String get note => 'Note';
  String get isMoneyIn => 'It is money in';
  String savedAs(String what, String amount) => 'Saved: $what $amount';

  // Add spending, for the stall
  String get forMyStall => 'For my stall';
  String get forMyStallHelp =>
      'Paid with your own money, not from the cash box. It comes off the night\'s profit.';
  String stallCostSaved(String amount, String from) =>
      'Saved as a stall cost: $amount. It counts on your first selling night from $from. Leave it out at pack up.';
  String get stallGoods => 'Goods for the stall';
  String removeCostAsk(String what) =>
      '$what: remove this cost? If other nights share it, they change too.';

  String get undo => 'Undo';
  String get moneyIn => 'Money in';
  String get moneyOut => 'Money out';
  String netWorking(String net, String inn, String out) =>
      'Net $net = in $inn − out $out';
  String get topUpsNote =>
      'Top-ups, rows you left out and stall payments are not counted.';
  String get whereItWent => 'Where it went';
  String percentWorking(String total) => '% = category ÷ total spent $total';
  String get noSpendingMonth => 'No spending this month.';
  String get recent => 'Recent';
  String get seeAll => 'See all';
  String get nothingYet => 'Nothing here yet.';
  String get allTransactions => 'All transactions';
  String get theNumbers => 'The numbers';
  String get theNumbersHint => 'Facts from this month, with the working.';
  String get noMoneyData =>
      'Add spending or upload a statement first, then the numbers show here.';
  String get searchTx => 'Search Shopee, GrabFood, Maybank…';
  String txCount(int n, String inn, String out) =>
      '$n transaction${n == 1 ? '' : 's'} · in $inn · out $out';
  String get tapTxHint =>
      'Tap one to change its category or leave it out of totals.';
  String get noMatches => 'No matches.';
  String get category => 'Category';
  String get leaveOut => 'Leave out of totals';
  String get leaveOutHint =>
      'For example moving money between your own accounts.';
  String get leftOut => 'left out';
  String get deleteTx => 'Delete transaction';
  String get deleteTxAsk => 'Delete this transaction?';
  String get whatForHint => 'Nasi lemak, Grab, petrol…';
  String get date => 'Date';
  String get amount => 'Amount';
  String get savedTx => 'Saved';

  // Upload statement
  String get uploadTitle => 'Upload statement';
  String get whichBank => 'Which bank or e-wallet?';
  String get chooseStatement => 'Choose your statement';
  String get chooseStatementHint => 'PDF from online banking, or a CSV export';
  String get statementPrivate =>
      'Your statement is read on this phone. Nothing is sent anywhere.';
  String reading(String name) => 'Reading $name…';
  String get pdfLocked =>
      'This PDF is locked. Enter its password (often your IC number or date '
      'of birth).';
  String get pdfWrongPassword => 'That password did not work. Try again.';
  String get password => 'Password';
  String get unlock => 'Unlock and read';
  String get passwordNotSaved =>
      'The password is used once to open the file and is not saved.';
  String get pdfScanned =>
      'This PDF looks like a scanned picture. Take a photo of the statement '
      'instead (Use a photo of a statement), or try a CSV export.';
  String get noRowsFound =>
      'No transactions found in this file. Try a CSV export from your bank.';
  String get wrongFileType => 'Please choose a PDF or CSV file.';
  String get couldNotRead => 'Could not read this file.';
  String foundRows(int n) => 'Found $n transaction${n == 1 ? '' : 's'}';
  String alreadyAdded(int n) => '$n already added (unticked)';
  String get untickWrong => 'Untick anything that looks wrong.';
  String get already => 'already added';
  String addRows(int n) => 'Add $n transaction${n == 1 ? '' : 's'}';
  String addedRows(int n) => 'Added $n transaction${n == 1 ? '' : 's'}';
  String qrFromStatement(int made, int matched) =>
      '. Stall QR: $made new'
      '${matched > 0 ? ', $matched already there (counted once)' : ''}.';
  String get stallQrTag => 'stall QR';
  String get sameQrTag => 'same as a QR payment you have';
  String get stallLabel => 'Stall';
  String get yourStatements => 'Your statements';
  String bankRange(int n, String from, String to) =>
      '$n transaction${n == 1 ? '' : 's'} · $from – $to';
  String get remove => 'Remove';
  String removeBankAsk(String bank) =>
      'Remove all uploaded $bank transactions?';

  // Money calendar
  String get greenDays => 'Green';
  String get orangeDays => 'Orange';
  String get redDays => 'Red';
  String days(int n) => '$n day${n == 1 ? '' : 's'}';
  String greenMeans(String threshold) =>
      'Salary or income of $threshold or more came in';
  String orangeMeans(String limit) => 'Normal: spent up to $limit';
  String redMeans(String limit) => 'Spent more than $limit';
  String limitIs(String limit, String how) => 'Daily limit $limit = $how.';
  String get fixedNotCounted => "Rent and bills don't count toward the limit.";
  String get moneyLegend => '+ big money in · • normal · ! over the limit';
  String get change => 'Change';
  String get noTxDay => 'No transactions on this day.';
  String get salaryDay => 'Big money in.';
  String overBy(String over, String spent, String limit) =>
      'Over your limit by $over = $spent − $limit.';
  String toSpare(String spare, String limit, String spent) =>
      'Within your limit, $spare to spare = $limit − $spent.';
  String get noDailySpending => 'No daily spending.';
  String fixedLeftOut(String fixed) =>
      ' Fixed bills of $fixed are not counted.';
  String get close => 'Close';

  // Money settings
  String get moneySettings => 'Calendar colours';
  String get moneySettingsHint => 'Daily spending limit and big money-in days';
  String get ownLimit => 'Daily spending limit · red above this';
  String ownLimitHint(String now, String how) =>
      'Now $now = $how. Leave empty for auto.';
  String get salaryThreshold => 'Green when income of at least';

  // Calendar
  String get calendarStall => 'Stall';
  String get calendarMoney => 'Money';
  String get calendarEmptyHint => 'Your nights and spending show here by day.';
  String get calendarStallEmpty =>
      'Your profit and loss nights show here once you start selling.';
  String get calendarLegend => '+ profit · − loss · × rest day · • selling day';
  String get sellingDay => 'Selling day';
  String get tapADay => 'Tap a day to see it here.';
  String get colourMeaning => 'What the colours mean';
  String get prevMonth => 'Previous month';
  String get nextMonth => 'Next month';
  String get monthConclusion => 'Month conclusion';
  String get stallMadeMoney => 'Your stall made money this month';
  String get stallLostMoney => 'Your stall lost money this month';
  String get stallBrokeEven => 'Your stall broke even this month';
  String get profitLabel => 'Profit';
  String get perNight => 'Per night';
  String get fullBreakdown => 'Full breakdown';
  String get soldItems => 'Sold';
  String get avgPrice => 'Avg price';
  String get costEach => 'Cost each';
  String get profitEach => 'Profit each';
  String eachItem(int sold, String price, String cost, String profit) =>
      '$sold sold. Each: price $price, cost $cost, profit $profit';
  String get bestNight => 'Best night';
  String get worstNight => 'Worst night';
  String get beforeYourTime =>
      'Profit is before paying yourself for your time.';
  String get noNightsInMonth => 'No nights this month.';

  // Me
  String get meTitle => 'Me';
  String get meEmptyHint => 'Your name and stall details go here.';
  String get editStall => 'Stall details';

  // + sheet
  String get addTitle => 'What do you want to add?';
  String get addDoneTonight => 'Done for tonight';
  String get addQrPayment => 'Add QR payment';
  String get addBoughtStock => 'Bought stock';
  String get addSpending => 'Add spending';
  String get addRead => 'Read a statement or TNG screenshots';
  String get addStatement => 'Upload statement';
  String get addSplitBill => 'Split a bill';
  String get loadError =>
      'Could not read your records. Close the app and open it again.';
  String get comingSoon => 'Not ready yet: coming in a later update.';
  String get setUpFirst => 'Set up your stall first, on the Stall tab.';

  // Split bill
  String get me => 'Me';
  String get splitTitle => 'Split a bill';
  String get splitNew => 'Split a new bill';
  String get trySampleReceipt => 'Try the sample receipt';
  String get sampleReceipt => 'Sample receipt';
  String get billTitleLabel => 'What was it?';
  String get billTitleHint => 'Shop name, for example Restoran Ali';
  String get splitStart => 'Got the receipt?';
  String get splitStartHelp =>
      'Take a photo. The app reads the items and prices on this phone.';
  String get typeItems => 'No receipt: type the items';
  String get tapWhatYouHad => 'Tap what you had';
  String tapWhatHad(String name) => 'Tap what $name had';
  String get tapHelp =>
      'Two people can tap the same item. The app shares the price.';
  String get nobodyYet => 'Nobody yet';
  String itemsLeft(int n) => '$n item${n == 1 ? '' : 's'} left';
  String get seeShares => 'See shares';
  String allTaken(int n) =>
      'All $n are taken. Take one off first, or pick "$everyone" if you '
      'shared it.';
  String get everyone => 'Everyone';
  String get tapWhatShared => 'Tap what everyone shared';
  String get billKept =>
      'Not finished yet. The bill is kept until you close the app.';
  String continueBill(String title) => 'Continue: $title';
  String get whoPaysWhat => 'Who pays what';
  String get youPaid => 'You paid';
  String get youPaidTheBill => 'You paid the bill';
  String get paysYou => 'Pays you';
  String stillOwedToYou(String amount) => '$amount still owed to you';
  String get total => 'Total';
  String get quickAskHelp => 'The price of the drink or dish you shared.';
  String get addFriend => 'Add a friend';
  String get friendName => 'Name';
  String get rename => 'Rename';
  String get addItem => 'Add item';
  String get editItem => 'Edit item';
  String get itemName => 'Item';
  String get itemPrice => 'Price of one';
  String get itemQty => 'How many';
  String get removeItem => 'Remove item';
  String get untapOne => 'Take one off';
  String unitsLeft(int n) => n == 0 ? 'all taken' : '$n left';
  String sharedBy(int n) => 'shared by $n';
  String get shareItem => 'We shared this';
  String get changeSharers => 'Change who shared';
  String whoShared(String item) => 'Who shared $item?';
  String get tickWhoShared => 'Tick at least one person.';
  String equalShare(String total, int n, String each) =>
      '$total ÷ $n ${n == 1 ? 'person' : 'people'} = $each each';
  String amountRange(String low, String high) => '$low to $high';
  String get chargesAfter => 'Service charge and SST are added after this.';
  String onlyOneShares(String name, String item) =>
      'Only 1 person is on $item ($name), so they pay for all of it.';
  String get quickSplit => 'Split one drink or dish';
  String get quickName => 'What was it? (optional)';
  String get quickItem => 'Shared drink';
  String get whoSharedIt => 'Who shared it?';
  String get quickNeeds => 'Tick who shared it, or add a friend.';
  String get chargesTitle => 'Service charge and SST';
  String get chargesAmounts => 'Printed amounts';
  String get chargesRates => 'Rates';
  String get serviceAmount => 'Service charge (RM)';
  String get sstAmount => 'SST (RM)';
  String get serviceRate => 'Service charge %';
  String get sstRate => 'SST %';
  String get receiptTotal => 'Total printed on the receipt';
  String get chargesHowAmounts => 'Shared by how much each person ate.';
  String get chargesHowRates =>
      'Service charge and SST are both worked out on the food only.';
  String get rateHint => 'Type a rate like 6 or 10';
  String get whoPaid => 'Who paid the bill?';
  String receiptMatches(String total) =>
      'Receipt total $total matches the bill.';
  String receiptDiffers(String printed, String bill) =>
      'Receipt total $printed, bill worked out $bill. '
      'Check prices, service charge and SST.';
  String get paidTheBill => 'Paid the bill';
  String pays(String name) => 'Pays $name';
  String get roundingNote =>
      'Rounding never costs the payer: they come out at most RM0.01 ahead.';
  String get saveBill => 'Save bill';
  String get startOver => 'Start over';
  String get billSaved => 'Bill saved';
  String paidBack(int paid, int n) => '$paid of $n paid back';
  String stillOwedTo(String amount, String name) =>
      '$amount still owed to $name';
  String get allSettled => 'All settled';
  String whatTheyHad(String name) => 'What $name had';
  String sendTo(String name) => 'Send to $name';
  String get sendToGroup => 'Send to group chat';
  String get copySummary => 'Copy summary';
  String get copied => 'Copied';
  String get noWhatsApp =>
      'Could not open WhatsApp. The message is copied instead.';
  String get markPaid => 'Mark as paid';
  String get paid => 'Paid';
  String get deleteBill => 'Delete bill';
  String get deleteBillAsk => 'Delete this bill? This cannot be undone.';
  String ownShare(String amount) => 'Own share $amount';
  String get whatYouHad => 'What you had';
  String get yourBills => 'Your bills';
  String get noBills =>
      'No saved bills yet. Split a bill and save it, and it shows here.';
  String get searchBills => "Search a shop or a friend's name";
  String get filterAll => 'All';
  String get filterOwed => 'Still owed';
  String get filterPaid => 'All paid';
  String get noBillsMatch => 'No bills match.';
  String get friendsOweYou => 'Friends owe you';
  String get youOwe => 'You owe';
  String acrossPeople(int n) =>
      'from $n share${n == 1 ? '' : 's'} not paid yet';
  String acrossBills(int n) => 'on $n bill${n == 1 ? '' : 's'}';
  String billLine(String date, String paidBy, int n) =>
      '$date · $paidBy · $n ${n == 1 ? 'person' : 'people'}';
  String get allPaidPill => 'All paid';
  String paidPill(int paid, int n) => '$paid/$n paid';

  // App lock (step 6)
  String get appLock => 'App lock';
  String get appLockHint => 'Ask for a PIN when the app opens';
  String get lockWhy =>
      'Ask for a PIN when the app opens or comes back after 2 minutes, so '
      'others using your phone can\'t see your money.';
  String get setPin => 'Set a PIN';
  String get changePin => 'Change PIN';
  String get turnOffLock => 'Turn off the lock';
  String get lockOn => 'The lock is on.';
  String get useFingerprint => 'Unlock with fingerprint too';
  String get fingerprintHint => 'The PIN always works as well.';
  String get noFingerprint =>
      'This phone has no fingerprint set up, so only the PIN unlocks.';
  String get choosePin => 'Choose a PIN, 4 to 6 numbers';
  String get repeatPin => 'Type the same PIN again';
  String get pinsDiffer => 'The two PINs were different. Start again.';
  String get pinLength => 'A PIN is 4 to 6 numbers.';
  String get pinSaved => 'PIN saved. The app now asks for it.';
  String get lockOff => 'The lock is off.';
  String get enterPin => 'Enter your PIN';
  String get enterOldPin => 'Enter your PIN first';
  String get wrongPin => 'Wrong PIN.';
  String waitToTry(int seconds) =>
      'Too many wrong tries. Try again in $seconds seconds.';
  String get unlockReason => 'Unlock Share2 Money';
  String get unlockFingerprint => 'Use fingerprint';
  String get forgotPinTitle => 'Forgot your PIN?';
  String get forgotPin =>
      'There is no way around it, to keep your money '
      'private. Clear the app\'s storage in your phone\'s Settings, then '
      'restore your latest backup.';
  String get ok => 'OK';

  // Backup and export (step 6)
  String get backupTitle => 'Backup and export';
  String get backupHint => 'Keep a copy of your records off this phone';
  String get backupWhy =>
      'Your records are only on this phone. A backup file keeps all of them: '
      'stall nights, QR payments, money and split bills. Save it to Google '
      'Drive or send it to yourself, so a lost phone doesn\'t lose them.';
  String get makeBackup => 'Make a backup';
  String get restoreBackup => 'Restore from a backup';
  String lastBackup(String when) => 'Last backup: $when';
  String get noBackupYet => 'No backup yet.';
  String backupDue(int nights) =>
      '$nights nights are only on this phone. Tap to make a backup.';
  String get backupSaved => 'Backup saved.';
  String get exportCsv => 'Export for Excel (CSV)';
  String get exportTxs => 'Transactions';
  String get exportNights => 'Stall nights';
  String get exportSaved => 'Saved.';
  String get saveFailed => 'Could not save the file. Try again.';
  String restoreAsk(String made, int txs, int nights, int bills) =>
      'Restore the backup made $made? It has $txs transaction'
      '${txs == 1 ? '' : 's'}, $nights stall night${nights == 1 ? '' : 's'} '
      'and $bills bill${bills == 1 ? '' : 's'}. Everything now in the app is '
      'replaced by it.';
  String get restore => 'Restore';
  String get restored => 'Backup restored.';
  String get notBackup => 'That file is not a Share2 Money backup.';
  String get backupTooNew =>
      'That backup was made by a newer version of the app. Update the app '
      'first.';
  String get backupDamaged =>
      'That backup file is damaged, so nothing was changed.';

  // My QR picture, theme, your data
  String get myQr => 'Show my QR';
  String get myQrHint => 'Your DuitNow / TNG QR, for customers to scan';
  String get myQrTitle => 'My QR';
  String get scanToPay => 'Scan to pay with DuitNow or Touch \'n Go';
  String get noQrYet => 'No QR picture yet';
  String get noQrHint =>
      'Add a picture of your DuitNow or TNG QR, from your gallery or a '
      'screenshot. Then show it to customers from here.';
  String get addQrPicture => 'Add QR picture';
  String get changeQrPicture => 'Change picture';
  String get removeQrPicture => 'Remove picture';
  String get removeQrAsk => 'Remove your QR picture from the app?';
  String get qrSaved => 'QR picture saved.';
  String get qrRemoved => 'QR picture removed.';
  String get notAPicture => 'That file is not a picture the app can read.';
  String get pictureBroken => 'This picture can\'t be shown. Add it again.';
  String get qrCheckNote =>
      'Check it once: scan it with another phone before your first night.';

  String get themeTitle => 'Theme';
  String get themeSystem => 'Same as phone';
  String get themeLight => 'Light';
  String get themeDark => 'Dark';

  String get yourData => 'Your data';
  String get yourDataHint => 'Where your records are, delete them all';
  // Usage counts: asked once on first open, then a switch in Me.
  String get usageAsk => 'May we count how this app is used?';
  String get usageWhat =>
      'This helps us see which screens are hard to use. We count only that a '
      'thing happened, like "night started" or "bill saved". The counts go to '
      'Google Firebase with a random ID, your phone model and rough area.';
  String get usageNever =>
      'Never sent: RM amounts, profit or loss, names, your places or photos.';
  String get usageYes => 'Yes';
  String get usageNo => 'No';
  String get usageLater =>
      'The app works the same either way. Change this anytime in Me.';
  String get usageSwitch => 'Count how the app is used';
  String get usageSwitchHint => 'Counts only. Never RM, names or photos.';
  List<String> get dataFacts => const [
    // PLACEHOLDER: update when Crashlytics is turned on (crash reports leave
    // the phone then). Keep in step with docs/privacy-policy.md.
    'Your records stay on this phone. The app has no account and sends '
        'none of your records anywhere.',
    'Statements and pictures are read on this phone.',
    'A backup goes only where you save it.',
    'Uninstalling the app deletes every record on this phone.',
  ];
  String get privacyPolicy => 'Privacy policy';
  String get deleteAll => 'Delete all records';
  String get deleteAllWhy =>
      'Deletes every stall night, QR payment, transaction, split bill and '
      'your stall setup from this phone. The app lock stays. Make a backup '
      'first if you may want them back.';
  String get deleteAllAsk =>
      'Delete every record on this phone? This can\'t be undone.';
  String get deleteEverything => 'Delete everything';
  String get allDeleted => 'Every record is deleted.';

  // Reading photos on the phone
  String get readingPhoto => 'Reading the photo…';
  String get photoFailed =>
      'Couldn\'t read that photo. Try again, or type it in.';
  String get scanReceipt => 'Scan the receipt';
  String get receiptFromGallery => 'Pick a receipt photo';
  String get noItemsFound =>
      'No items found in that photo. Try again with the whole receipt flat '
      'and in good light, or type the items.';
  String get scannedTitle => 'Read from your photo';
  String get scannedCheck =>
      'Check each item and price against the receipt. Tap an item to fix '
      'it, or add one that was missed.';
  String itemsVsSubtotal(String items, String sub) =>
      'Items add up to $items, but the receipt\'s subtotal is $sub: an item '
      'may be missing or misread.';
  String roundingLeftOut(String r, String total) =>
      'The receipt\'s rounding ($r) is left out, so the bill is $total.';
  String notReadRows(int n) => 'Not read as items ($n)';

  // TNG screenshots
  String get addScreenshots => 'Add TNG screenshots';
  String get screenshotsTitle => 'TNG screenshots';
  String get screenshotsWhy =>
      'Take screenshots of your Touch \'n Go eWallet transaction history, '
      'with the dates showing, then pick them here. The app reads them on '
      'this phone and shows what it found before adding anything.';
  String get pickScreenshots => 'Pick screenshots';
  String get pickMoreScreenshots => 'Pick more screenshots';
  String get noPaymentsFound =>
      'No payments found. Pick screenshots of the transaction history page, '
      'with the dates showing.';
  String foundPayments(int n) => 'Found $n payment${n == 1 ? '' : 's'}';
  String alreadyHaveQr(int n) =>
      '$n look${n == 1 ? 's' : ''} like payments you already have '
      '(unticked)';
  String leftOutPayments(int n) =>
      '$n left out: failed, cancelled, or no date on the screenshot';
  String get foundCheck =>
      'Untick any that look wrong. You decide business or personal on the '
      'QR payments screen.';
  String get looksBusiness => 'looks like business';
  String get looksPersonal => 'looks personal';
  String get notSure => 'not sure';
  String addPayments(int n) => 'Add $n payment${n == 1 ? '' : 's'}';
  String addedQr(int n) =>
      'Added $n QR payment${n == 1 ? '' : 's'}. Check them under QR payments.';

  String get renameOrRemove => 'rename or remove';
  String get holdToRename => 'Hold a name to rename or remove it.';

  // Statement photos
  String get statementPhoto => 'Use a photo of a statement';
  String get takePhoto => 'Take a photo';
  String get fromGallery => 'Pick from gallery';
  String get noRowsInPhoto =>
      'No transactions found in that photo. Take it flat, in good light, '
      'with the dates and amounts showing.';

  // Money words
  String get untung => 'Profit';
  String get rugi => 'Loss';

  // Language
  String get languageTitle => 'Language';

  // Dates (intl patterns) and calendar heads, Monday first
  String get dayPattern => 'EEE d MMM';
  String get dayYearPattern => 'EEE d MMM yyyy';
  String get shortDayPattern => 'd MMM';
  String get monthPattern => 'MMMM yyyy';
  String get timePattern => 'h:mm a';
  List<String> get weekdayHeads => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  // Stall working. [result] is "Profit RM84.50" or "Loss RM12.00".
  String cashWorking(
    String sales,
    String end,
    String start,
    String supplies,
    String taken, {
    String? fee,
  }) =>
      'Cash sales $sales = box at the end $end − starting cash $start '
      '+ paid from the box $supplies + taken for yourself $taken'
      '${fee == null ? '' : ' + stall fee from the box $fee'}';
  String get notPackedUp => 'Not packed up yet';
  String stockWorking(String name, String cost, int nights) =>
      nights == 1 ? '$name: $cost' : '$name: $cost ÷ $nights nights';
  String stallWorking(String result, String sales, String costs) =>
      '$result = sales $sales − costs $costs';
  String nightWorking(String result, String cash, String qr, String costs) =>
      '$result = cash $cash + QR $qr − costs $costs';
  String costsWorking(
    String costs,
    String fees,
    String supplies,
    String qrOut,
    String stock, {
    String? goods,
  }) =>
      'Costs $costs = stall fee $fees + paid from the box $supplies '
      '+ paid by QR $qrOut + stock $stock'
      '${goods == null ? '' : ' + cost of goods $goods'}';
  String eachNightWorking(int sold) => 'Each = night total ÷ $sold sold';
  String eachMonthWorking(int sold) => 'Each = month total ÷ $sold sold';
  String monthWorking(String sales, String costs) =>
      '= sales $sales − costs $costs';
  String perNightWorking(String profit, int nights, int up, int down) =>
      '= $profit ÷ ${nightsCount(nights)} ($up profit, $down loss)';
  String spotWorking(String profit, int nights) =>
      '$profit ÷ $nights night${nights == 1 ? '' : 's'}';
  String trendWorking(int percent, String how) => percent == 0
      ? 'Sales about the same as the 4 weeks before: $how'
      : 'Sales ${percent > 0 ? 'up' : 'down'} ${percent.abs()}% on the '
            '4 weeks before: $how';
  String dateAtPlaces(String date, String places) => '$date at $places';

  // Money working
  String get ownLimitHow => 'your own daily limit';
  String autoLimitHow(String income, String fixed) =>
      '70% × (average income $income − fixed bills $fixed) ÷ 30 days';
  String startLimitHow(String limit) =>
      'a starting limit of $limit (add your income to tune it)';
  String autoLimit(String limit, String how) => 'Auto: $limit = $how.';
  String spendingWorking(int percent, int days, String how) {
    final word = percent > 0
        ? 'up $percent%'
        : percent < 0
        ? 'down ${-percent}%'
        : 'the same';
    return 'Spending $word on days 1 to $days of last month: $how';
  }

  String inAmount(String amount) => 'in $amount';
  String outAmount(String amount) => 'out $amount';
  String spentAmount(String amount) => 'spent $amount';

  // The numbers
  String get savingsRate => 'Savings rate';
  String keptWorking(int rate, String net, String income) =>
      'You kept $rate% of your income: net $net ÷ income $income.';
  String overspentWorking(int rate, String net, String income) =>
      'You spent more than came in: net $net ÷ income $income = −$rate%.';
  String get weekendVsWeekday => 'Weekend vs weekday';
  String weekendWorking({
    required String weekendAverage,
    required String weekend,
    required int weekendDays,
    required String weekdayAverage,
    required String weekday,
    required int weekdayDays,
    required String times,
  }) =>
      'On weekends you spend $weekendAverage a day ($weekend ÷ '
      '$weekendDays days), against $weekdayAverage on weekdays ($weekday ÷ '
      '$weekdayDays days): $times×.';
  String get fixedCommitments => 'Fixed commitments';
  String fixedWorking(String fixed, int percent, String rest, String spent) =>
      'Rent and bills took $fixed, $percent% of spending. '
      'Day-to-day spending was $rest = $spent − $fixed.';
  String get overLimitDays => 'Over-limit days';
  String overLimitWorking(int n, String limit) =>
      '$n red day${n == 1 ? '' : 's'} this month, each above your daily '
      'limit of $limit.';
  String get regularPayments => 'Regular payments';
  String regularWorking(String names) =>
      'These came out in two or more months: $names.';

  String categoryName(Category c) => switch (c) {
    Category.income => 'Income',
    Category.topUp => 'Top-up',
    Category.food => 'Food & drinks',
    Category.groceries => 'Groceries',
    Category.transport => 'Transport',
    Category.shopping => 'Shopping',
    Category.bills => 'Bills',
    Category.rent => 'Rent & home',
    Category.fun => 'Fun & subscriptions',
    Category.transfers => 'Transfers',
    Category.others => 'Others',
  };
  String get otherBank => 'Other';

  // Why a payment was guessed business or personal
  String get guessSmallQr => 'Small QR payment, looks like a customer';
  String get guessBigTransfer =>
      'Big transfer in, could be family or savings, not a sale';
  String get guessReload => 'Reload or refund, not a sale';
  String get guessReceived => 'Money received, probably a customer';
  String get guessSupplies => 'Looks like stock or supplies for the stall';
  String get guessPersonal => 'Looks like personal spending';
  String get guessNotSure => 'Not sure, please decide';
  String get paymentReceived => 'Payment received';
  String get payment => 'Payment';

  // Split bill working and messages
  String billWorking(String bill, String food, String? service, String? sst) =>
      'Bill $bill = food $food'
      '${service == null ? '' : ' + service charge $service'}'
      '${sst == null ? '' : ' + SST $sst'}';
  String get serviceCharge => 'Service charge';

  /// [each] is empty, or "2 × RM3.00 = " with its space at the end.
  String sharedWorking(String name, String each, String total, int people) =>
      '$name ($each$total shared ÷ $people)';
  String chargeEqualWorking(String charge, String total, int people) =>
      '$charge: $total ÷ $people people';
  String chargeWorking(String charge, String mine, String food, String total) =>
      '$charge: $mine ÷ $food food × $total';
  String get rounding => 'Rounding';
  String get roundingPayer => 'Rounding (payer never loses)';
  String get untitledBill => 'Bill';
  String namePaid(String name) => '$name paid';
  String messageHello(String name, String bill, String date) =>
      'Hi $name! Your share for $bill ($date):';
  String messageTotal(String amount) => 'Total: $amount';
  String messagePay(String payer) => 'Please pay $payer. Thanks!';
  String messagePayBack(String payer) => '$payer paid. Please pay back:';
  String get messagePaid => 'paid';
  String get messageEnd => '— split with Share2 Money';

  /// You, in "Please pay me" and "I paid".
  String get meAsPayee => 'me';
  String get meAsPayer => 'I';
  String get subtotal => 'Subtotal';
  String get receiptTotalLine => 'TOTAL';

  // PIN pad, for screen readers
  String pinTyped(int n) => '$n of 6';

  // Sample stall
  String get sampleStallName => 'Matcha Mood (sample)';
  String get samplePowder => 'Matcha powder 1kg';
  String get sampleMilk => 'Fresh milk 10L';
  String get sampleCups => 'Cups and lids (500)';

  // CSV export
  List<String> get csvTxHeader => const [
    'Date',
    'Description',
    'Money in (RM)',
    'Money out (RM)',
    'Category',
    'Bank',
    'Counted in totals',
  ];
  List<String> get csvNightHeader => const [
    'Night',
    'Places',
    'Sold',
    'Cash sales (RM)',
    'QR in (RM)',
    'Stall fees (RM)',
    'Supplies paid in cash (RM)',
    'Cost of goods (RM)',
    'Paid by QR (RM)',
    'Stock used (RM)',
    'Costs (RM)',
    'Profit (RM)',
    'Not selling',
  ];
  String get csvYes => 'Yes';
  String get csvNo => 'No';
  String get csvNoStall => 'No (stall)';

  // Fixes from the 23 Dec test
  String get qrAskAll => 'QR money tonight, all stalls?';
  String get qrAskAllHelp =>
      'Type the total for all your stalls tonight, not just this one. '
      'It is shared between the stalls by their cash sales, so this stall\'s '
      'share can change until the last one is packed up.';
  String get cashBelowZeroTitle => 'Please check the cash';
  String cashBelowZero(String working) =>
      '$working.\n\nCash sales can\'t be below zero. Check the cash in the box, '
      'your starting cash, and what you paid from the box.';
  String get checkAgain => 'Check again';
  String get changeStart => 'Change starting cash';
  String get leavePackUpAsk =>
      'Leave pack up? Nothing is saved yet. This stall stays open until '
      'you pack it up.';
  String get leave => 'Leave';
  String get keepPackingUp => 'Keep packing up';
  String get addThisNight => 'Add this night';
  String get needPlaceName => 'Give the place a name';

  // TNG fee counter
  String get tngTitle => 'TNG fee counter';
  String get tngHint => 'TNG merchant QR money and the 0.5% fee';
  String tngThisMonth(String sum, String limit) =>
      'TNG this month: $sum of $limit';
  String get tngAsk => 'How much of it was TNG merchant QR?';
  String get tngNone => 'None';
  String get tngAll => 'All of it';
  String get tngPart => 'Part of it';
  String tngPartOf(String sum) => 'Part: $sum';
  String get tngPartAsk => 'How much was TNG?';
  String get tngPartHelp =>
      'Only money paid to your TNG merchant QR. Leave out your bank\'s QR and your personal QR.';
  String tngTooMuch(String sum) =>
      'The TNG part ($sum) can\'t be more than all the QR money.';
  String get tngCollected => 'Through your TNG merchant QR';
  String tngOfLimit(String limit) => 'of $limit';
  String tngLeft(String left, String limit) =>
      '$left more until $limit. Up to there, the whole fee is paid back.';
  String tngOver(String limit) =>
      'Over $limit, so there is no refund. The fee is on the whole month, the first $limit too.';
  String get tngNoFeeYet =>
      'No fee for this month. It starts on 1 January 2027.';
  String get tngFee => 'Fee TNG takes';
  String tngRefund(String day) => 'Paid back by $day';
  String get tngCost => 'You pay';
  String tngNotMarked(int n, String sum) =>
      '$n night${n == 1 ? '' : 's'} with $sum QR money not marked as TNG or not, so not counted here. Open the night, tap the stall and choose.';
  String get tngNotes =>
      'This is an estimate from the numbers you type. TNG rounds the fee on each payment, so its number can differ by a few sen. The fee is not taken off your profit in this app. Money paid to a bank\'s QR is not counted here.';

  // Saving online (web version)
  String get onlineTitle => 'Save online';
  String get savesByItself => 'Every change is saved online by itself';
  String get onlineWhy =>
      'Your records are only in this browser. If it is cleared, they are gone. With an account, every change is also saved online by itself, and you can open your records on another phone or computer.';
  String get onlineCard =>
      'Your records are only in this browser. Tap to save them online.';
  String get onlineChooseCard =>
      'This browser and your online copy are different. Tap to choose.';
  String get onlineSignInCard =>
      'New changes are not being saved online. Tap to sign in again.';
  String get makeAccount => 'Make an account';
  String get haveAccount => 'I have an account';
  String get signIn => 'Sign in';
  String get accountName => 'Account name';
  String get accountNameHelp =>
      'Your phone number, or any name you will remember';
  String get accountNameShort => 'At least 3 letters or numbers';
  String get newPassword => 'New password';
  String get passwordShort => 'At least 8 letters or numbers';
  String get showPassword => 'Show password';
  String get forgotPassword => 'Forgot your password?';
  String get recoveryCode => 'Recovery code';
  String get recoveryCodeHelp => 'The 16 letters and numbers you wrote down';
  String get setNewPassword => 'Set new password';
  String get writeCodeDown => 'Write this code down';
  String get writeCodeWhy =>
      'It is the only way back in if you forget your password. It is shown only once, and nobody can look it up for you.';
  String get copyCode => 'Copy the code';
  String get codeCopied => 'Code copied.';
  String get codeWritten => 'I wrote it down';
  String signedInAs(String name) => 'Signed in as $name';
  String get savedOnline => 'Saved online';
  String savedOnlineAt(String when) => 'Last change saved: $when';
  String get savingOnline => 'Saving…';
  String get notSavedYet => 'Not saved online yet';
  String get noInternet =>
      'No internet right now. Your records are safe in this browser and will be saved online when you are connected.';
  String get tryAgain => 'Try again';
  String get noConnection =>
      'Can\'t reach the server. Check your internet and try again.';
  String get wrongSignIn => 'The account name or password is wrong.';
  String get wrongCode => 'The account name or recovery code is wrong.';
  String get nameTaken =>
      'That name is already used. Pick another, or sign in if it is yours.';
  String get tooManySignIns =>
      'Too many tries. Wait 15 minutes, then try again.';
  String get signedOutOnline =>
      'You have been signed out. Sign in again to keep saving online.';
  String get onlineTooBig =>
      'There are too many records to save online. Make a backup file instead.';
  String get onlineTooNew =>
      'Your online copy was made by a newer version. Close this page and open it again.';
  String get onlineDamaged =>
      'The online copy can\'t be read. Nothing here was changed.';
  String get onlineChanged =>
      'Your records changed in the middle of this. Try again.';
  String get chooseTitle => 'Which records do you want to use?';
  String get chooseWhy =>
      'They were changed in two places. The one you don\'t pick is kept for 30 days under older saves.';
  String get copyHere => 'In this browser';
  String get copyOnline => 'Online copy';
  String copyHas(int nights, int txs, int bills) =>
      '$nights stall night${nights == 1 ? '' : 's'}, $txs transaction${txs == 1 ? '' : 's'}, $bills bill${bills == 1 ? '' : 's'}';
  String get copyEmpty => 'No records: they were deleted';
  String copyFrom(String when) => 'Saved $when';
  String get useThis => 'Use this one';
  String get olderSaves => 'Older saves';
  String get noOlderSaves => 'No older saves yet.';
  String goBackAsk(String when, String what) =>
      'Go back to the save from $when? It has $what. What you have now is kept under older saves.';
  String get goBack => 'Go back to it';
  String get wentBack => 'Done. You are back at that save.';
  String get signOut => 'Sign out';
  String get signOutAsk =>
      'Your records are saved online first, then removed from this browser. Sign in again to see them.';
  String get signOutNotSaved =>
      'Not signed out, because your latest records are not saved online yet. Connect to the internet and try again.';
  String get notMyAccount => 'Use a different account';
  String notMyAccountAsk(String name) =>
      'This removes the records of $name from this browser. Changes not saved online yet are lost.';
  String get removeHere => 'Remove from this browser';
  String get deleteAccount => 'Delete online account';
  String get deleteAccountWhy =>
      'Deletes the account and every copy of your records online. The records in this browser stay.';
  String get deleteAccountAsk =>
      'Delete your online account? This can\'t be undone.';
  String get accountDeleted => 'Online account deleted.';
  String get photoOnlyInApp =>
      'Reading photos only works in the Android app for now. Here, type it in.';
  String get backupWhyWeb =>
      'A backup file keeps all your records: stall nights, QR payments, money and split bills. Keep one somewhere outside this browser, also if you save online.';
  String get deleteAllWhyWeb =>
      'Deletes every stall night, QR payment, transaction, split bill and your stall setup from this browser. If you are signed in, every online copy is deleted too. Make a backup file first if you may want them back.';
  String get deleteAllAskWeb =>
      'Delete every record here and online? This can\'t be undone.';
  List<String> get dataFactsWeb => const [
    // Keep in step with docs/privacy-policy.md.
    'Your records are kept in this browser. Nothing is saved online unless you make an account.',
    'With an account, a copy of your records is kept on our server at Cloudflare. Only someone signed in to your account can open it in the app.',
    'We don\'t sell or share your records.',
    'Statements are read in this browser. They are not sent anywhere.',
    'Clearing the browser deletes the records in it. Online copies stay until you delete them.',
  ];
}
