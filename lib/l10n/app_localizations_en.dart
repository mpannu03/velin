// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Velin';

  @override
  String get navigationHome => 'Home';

  @override
  String get navigationReader => 'Reader';

  @override
  String get navigationTools => 'Tools';

  @override
  String get navigationSettings => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDescription =>
      'System follows the light or dark mode of your computer.';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsOpeningZoom => 'Open documents at';

  @override
  String get settingsZoomComfortable => 'Comfortable';

  @override
  String get settingsZoomFitWidth => 'Fit width';

  @override
  String get settingsZoomWholePage => 'Whole page';

  @override
  String get settingsZoomComfortableDescription =>
      'Pages fill the window, but never get too wide to read easily.';

  @override
  String get settingsZoomFitWidthDescription =>
      'Pages always fill the width of the window.';

  @override
  String get settingsZoomWholePageDescription =>
      'You see one full page without scrolling.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsRememberRecents => 'Remember recent documents';

  @override
  String get settingsRememberRecentsDescription =>
      'Lists them on Home and reopens each one where you stopped reading.';

  @override
  String get settingsRememberRecentsOffDescription =>
      'Nothing new is remembered. Earlier documents stay on Home until you clear them.';

  @override
  String get settingsClearRecents => 'Clear recent documents';

  @override
  String get settingsClearRecentsDescription =>
      'Forgets the list, the covers and your place in each document.';

  @override
  String get settingsClearRecentsButton => 'Clear…';

  @override
  String get settingsClearRecentsTitle => 'Clear recent documents?';

  @override
  String get settingsClearRecentsMessage =>
      'Velin forgets which documents you opened and where you stopped reading. The files themselves are not touched.';

  @override
  String get settingsClearRecentsAction => 'Clear';

  @override
  String get commonOpenDocument => 'Open Document';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonSave => 'Save';

  @override
  String get commonPassword => 'Password';

  @override
  String commonPageNumber(int page) {
    return 'Page $page';
  }

  @override
  String get mobileLayoutUnavailable =>
      'This screen isn\'t available on mobile yet.';

  @override
  String get dialogEnterPassword => 'Enter Password';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get workspaceOpenFailedTitle => 'Couldn\'t open this document';

  @override
  String get workspaceOpenPasswordTitle => 'This document is locked';

  @override
  String get workspaceOpenPasswordDescription =>
      'Enter its password to read it.';

  @override
  String get workspaceOpenEnterPassword => 'Enter password';

  @override
  String get readerNoDocumentOpen => 'No document open';

  @override
  String get readerNoDocumentOpenDescription => 'Open a file to start reading.';

  @override
  String get homeTitleEmpty => 'Open your first document';

  @override
  String get homeSubtitleEmpty =>
      'Open a PDF or drop one on this window. Velin remembers your place on this device.';

  @override
  String get homeOpenDocument => 'Open a file';

  @override
  String get homeOpening => 'Opening…';

  @override
  String get homeColumnFolder => 'Folder';

  @override
  String get homeAllTools => 'All tools';

  @override
  String get homeAllDocuments => 'All documents';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeSearchHint => 'Search by name or folder…';

  @override
  String get homeSortLastOpened => 'Last opened';

  @override
  String get homeSortProgress => 'Progress';

  @override
  String get homeSortName => 'Name';

  @override
  String homeNoMatches(String query) {
    return 'No matches for \"$query\".';
  }

  @override
  String homePageProgress(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get homeKeepReading => 'Keep reading';

  @override
  String get homeOpenAgain => 'Open again';

  @override
  String homeStoppedAt(int current, int total) {
    return 'You stopped on page $current of $total';
  }

  @override
  String homeFinishedAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'You finished all $total pages',
      one: 'You finished the only page',
    );
    return '$_temp0';
  }

  @override
  String get homeFinished => 'Finished';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String timeHoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String timeDaysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '${weeks}w ago';
  }

  @override
  String get menuApp => 'Menu';

  @override
  String get menuFile => 'File';

  @override
  String get menuView => 'View';

  @override
  String get menuHelp => 'Help';

  @override
  String get commandOpenDocument => 'Open…';

  @override
  String get commandSettings => 'Settings…';

  @override
  String get commandToggleFullScreen => 'Full screen';

  @override
  String get commandOpenLogsFolder => 'Open logs folder';

  @override
  String get commandAbout => 'About Velin';

  @override
  String get commandQuit => 'Quit';

  @override
  String get commandOpenLogsFolderFailed => 'Couldn\'t open the logs folder.';

  @override
  String get commandLogsUnavailable =>
      'Logging to a file is turned off, so there is no logs folder.';

  @override
  String get dropFilesToOpen => 'Drop PDF files to open them';

  @override
  String get aboutDescription => 'A free, open-source PDF app.';

  @override
  String get aboutLicense =>
      'Licensed under the GNU Affero General Public License v3.0.';

  @override
  String get panelComments => 'Comments';

  @override
  String get panelBookmarks => 'Bookmarks';

  @override
  String get panelSearch => 'Search';

  @override
  String get panelDictionary => 'Dictionary';

  @override
  String get panelDictionaryHint => 'Look up a word...';

  @override
  String get panelDictionaryClear => 'Clear dictionary lookup';

  @override
  String get panelDictionaryEmpty =>
      'Select any word on the page to look it up. Definitions come from Wiktionary and need a connection.';

  @override
  String get panelDictionaryNotFound => 'No definition found';

  @override
  String get toolZoomIn => 'Zoom in';

  @override
  String get toolZoomOut => 'Zoom out';

  @override
  String get toolFitWidth => 'Fit width';

  @override
  String get toolFitPage => 'Fit page';

  @override
  String get toolPreviousPage => 'Previous page';

  @override
  String get toolNextPage => 'Next page';

  @override
  String get toolPageNumber => 'Page number';

  @override
  String get panelToolsTitle => 'Use on this document';

  @override
  String toolPageTotal(int total) {
    return 'of $total';
  }

  @override
  String get panelClose => 'Close panel';

  @override
  String get readerToolbar => 'Reader toolbar';

  @override
  String toolPageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get panelSearchInDocument => 'Search in Document...';

  @override
  String get panelSearchClear => 'Clear Search';

  @override
  String get panelSearchToggleCaseSensitivity => 'Toggle Case Sensitivity';

  @override
  String get panelSearchEnterText => 'Enter text to search';

  @override
  String get panelSearchNoMatchFound => 'No match found';

  @override
  String panelSearchResultCount(int count) {
    return '$count results found';
  }

  @override
  String get panelCommentsEmpty => 'No comments';

  @override
  String get panelCommentUntitled => 'Annotation';

  @override
  String get panelBookmarkEmpty => 'No bookmarks';

  @override
  String get toolsMergePdf => 'Merge';

  @override
  String get toolsSplitPdf => 'Split';

  @override
  String get toolsExtractPdf => 'Extract pages';

  @override
  String get toolsCompressPdf => 'Compress';

  @override
  String get toolsPdfToImage => 'PDF to image';

  @override
  String get toolsImageToPdf => 'Image to PDF';

  @override
  String get toolsRotatePdf => 'Rotate';

  @override
  String get toolsProtectPdf => 'Protect';

  @override
  String get toolsUnlockPdf => 'Unlock';

  @override
  String get toolsWatermark => 'Watermark';

  @override
  String get toolsCategoryArrange => 'Arrange pages';

  @override
  String get toolsCategoryChange => 'Change the file';

  @override
  String get toolsCategorySecurity => 'Lock and unlock';

  @override
  String get toolsSettingsEmptyTitle => 'No options yet';

  @override
  String get toolsSettingsEmpty =>
      'Add a file and this tool\'s options will appear here.';

  @override
  String get toolsSearchHint => 'Find a tool…';

  @override
  String toolsNoMatches(String query) {
    return 'No tools match \"$query\".';
  }

  @override
  String get toolsIntro =>
      'You pick the file after you pick the tool. Everything stays on this device.';

  @override
  String get toolsIntroWithDocument =>
      'Tools start with the document you have open. Everything stays on this device.';

  @override
  String get toolsSourceOther => 'Choose another file';

  @override
  String get toolsChangeFolder => 'Change';

  @override
  String get toolsSaveInLabel => 'Save in';

  @override
  String toolsMergeButtonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merge $count pages',
      one: 'Merge 1 page',
    );
    return '$_temp0';
  }

  @override
  String toolsMergeFromFiles(int pages, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return '$_temp0 from $_temp1';
  }

  @override
  String toolsMergeFiles(int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'files',
      one: 'file',
    );
    return '$_temp0';
  }

  @override
  String toolsMergePagesOf(int selected, int total) {
    return '$selected of $total pages';
  }

  @override
  String get toolsMergeCheckPages => 'Check the page numbers';

  @override
  String get toolsMergePagesField => 'Pages';

  @override
  String get toolsMergePagesNone => 'None';

  @override
  String get toolsMergePagesAll => 'All';

  @override
  String get toolsMergeWarningNoPages => 'Choose at least one page to merge.';

  @override
  String get toolsMoveFileUp => 'Move file up';

  @override
  String get toolsMoveFileDown => 'Move file down';

  @override
  String get toolsReorderFile => 'Drag to reorder';

  @override
  String get toolsMergePdfDescription => 'Join several PDFs into one';

  @override
  String get toolsSplitPdfDescription => 'Cut one PDF into several';

  @override
  String get toolsExtractPdfDescription => 'Save some pages as a new PDF';

  @override
  String get toolsCompressPdfDescription => 'Make the file smaller';

  @override
  String get toolsPdfToImageDescription => 'Save each page as a picture';

  @override
  String get toolsImageToPdfDescription => 'Turn pictures into a PDF';

  @override
  String get toolsRotatePdfDescription => 'Turn one page or all of them';

  @override
  String get toolsProtectPdfDescription => 'Ask for a password to open it';

  @override
  String get toolsUnlockPdfDescription => 'Remove a password you know';

  @override
  String get toolsWatermarkDescription => 'Stamp text or an image on pages';

  @override
  String get toolsMergeIntro =>
      'Click a page to leave it out. Files join from top to bottom.';

  @override
  String get toolsInputSectionTitle => 'Input PDFs';

  @override
  String get toolsAddFiles => 'Add files';

  @override
  String get toolsNoFilesTitle => 'No files added';

  @override
  String get toolsMergeNoFilesDescription =>
      'Add one or more PDF files to combine them.';

  @override
  String get toolsOutputSectionTitle => 'Output';

  @override
  String get toolsOutputFileNameLabel => 'File name';

  @override
  String get toolsChooseFolder => 'Choose folder';

  @override
  String get toolsChooseOutputFolder => 'Choose an output folder';

  @override
  String get toolsMergeButton => 'Merge';

  @override
  String get toolsMergeSubmitting => 'Merging…';

  @override
  String get toolsMergeButtonDisabledHint =>
      'Add files and choose an output location to continue.';

  @override
  String get toolsRemoveFile => 'Remove file';

  @override
  String get toolsPagesLabel => 'Page Selection';

  @override
  String get toolsPagesHint => 'e.g. 1-5, 8, last';

  @override
  String toolsFileCount(int count) {
    return '$count files';
  }

  @override
  String get toolsMergeWarningNoFiles => 'Add at least one PDF file to merge.';

  @override
  String get toolsMergeWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsMergeWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsMergeSuccess => 'PDF merged successfully.';

  @override
  String get toolsMergeFailed => 'Could not merge the PDFs.';

  @override
  String toolsMergePageSelectionInvalid(String file) {
    return 'Check the page selection for $file.';
  }

  @override
  String toolsPreviewPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String toolsPreviewMorePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more pages',
      one: '+1 more page',
    );
    return '$_temp0';
  }

  @override
  String get toolsPreviewUnavailable =>
      'No preview for this file. It may be password protected.';

  @override
  String get toolsChooseFile => 'Choose file';

  @override
  String get toolsReplaceFile => 'Replace file';

  @override
  String get toolsNoFileSelected => 'No file selected';

  @override
  String get toolsChooseFileHint => 'Choose a file to get started';

  @override
  String get toolsSplitIntro => 'Cut one PDF into several.';

  @override
  String get toolsSplitSourceSectionTitle => 'Source PDF';

  @override
  String get toolsSplitModeSectionTitle => 'Split by';

  @override
  String get toolsSplitModeByPageCount => 'Page count';

  @override
  String get toolsSplitModeBySelection => 'Ranges';

  @override
  String get toolsSplitModeExtractAll => 'Every page';

  @override
  String get toolsSplitPagesPerFileLabel => 'Pages per file';

  @override
  String get toolsSplitPagesPerFileHint => 'e.g. 5';

  @override
  String get toolsSplitSelectionAdd => 'Add pages';

  @override
  String get toolsSplitSelectionHint =>
      'Add groups of pages — each group becomes its own PDF.';

  @override
  String get toolsSplitSelectionRemove => 'Remove pages';

  @override
  String get toolsSplitExtractAllInfo =>
      'Every page will be saved as its own separate PDF file.';

  @override
  String get toolsSplitButton => 'Split PDF';

  @override
  String get toolsSplitSubmitting => 'Splitting…';

  @override
  String get toolsSplitButtonDisabledHint =>
      'Choose a file, a split option and an output location to continue.';

  @override
  String get toolsSplitWarningNoFile => 'Choose a PDF file to split.';

  @override
  String get toolsSplitWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsSplitWarningPagesPerFile =>
      'Enter a page count greater than zero.';

  @override
  String get toolsSplitWarningNoSelection => 'Add at least one page selection.';

  @override
  String toolsSplitSuccess(int count) {
    return 'PDF split into $count files.';
  }

  @override
  String get toolsSplitFailed => 'Could not split the PDF.';

  @override
  String get toolsSplitSelectionInvalid => 'Check your page selections.';

  @override
  String get toolsExtractWarningNoFile => 'Choose a pdf file to extract.';

  @override
  String get toolsExtractWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsExtractWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsExtractSuccess => 'PDF extracted successfully.';

  @override
  String get toolsExtractFailed => 'Could not extract from the PDF.';

  @override
  String get toolsExtractButton => 'Extract PDF';

  @override
  String get toolsExtractIntro => 'Pull selected pages out into a new PDF.';

  @override
  String get toolsExtractSourceSectionTitle => 'Source PDF';

  @override
  String get toolsExtractSelectionSectionTitle => 'Pages to extract';

  @override
  String get toolsExtractSelectionHint => 'e.g. 1-5, 8, last';

  @override
  String get toolsExtractSubmitting => 'Extracting…';

  @override
  String get toolsExtractButtonDisabledHint =>
      'Choose a file, pages and an output location to continue.';

  @override
  String get toolsExtractSelectionInvalid =>
      'Check the pages you want to extract.';

  @override
  String get toolsRotateIntro =>
      'Turn pages a quarter, half or three quarters of the way around.';

  @override
  String get toolsRotateSourceSectionTitle => 'Source PDF';

  @override
  String get toolsRotateDirectionSectionTitle => 'Rotation';

  @override
  String get toolsRotateDirection90 => 'Right 90°';

  @override
  String get toolsRotateDirection180 => '180°';

  @override
  String get toolsRotateDirection270 => 'Left 90°';

  @override
  String get toolsRotatePagesSectionTitle => 'Pages to rotate';

  @override
  String get toolsRotateScopeAll => 'All pages';

  @override
  String get toolsRotateScopeSelected => 'Selected pages';

  @override
  String get toolsRotateSelectionHint => 'e.g. 1-5, 8, last';

  @override
  String get toolsRotateSelectionHelper =>
      'Only the pages you pick are turned. Everything else stays as it is.';

  @override
  String get toolsRotateSelectionInvalid =>
      'Check the pages you want to rotate.';

  @override
  String get toolsRotateWarningNoFile => 'Choose a pdf file to rotate.';

  @override
  String get toolsRotateWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsRotateWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsRotateWarningNoSelection =>
      'Enter the pages you want to rotate.';

  @override
  String get toolsRotateSuccess => 'PDF rotated successfully.';

  @override
  String get toolsRotateFailed => 'Could not rotate the PDF.';

  @override
  String get toolsRotateButton => 'Rotate PDF';

  @override
  String get toolsRotateSubmitting => 'Rotating…';

  @override
  String get toolsRotateButtonDisabledHint =>
      'Choose a file, a rotation and an output location to continue.';

  @override
  String get toolsPdfToImageIntro =>
      'Convert the pages of a PDF into image files.';

  @override
  String get toolsPdfToImageSourceSectionTitle => 'Source PDF';

  @override
  String get toolsPdfToImageFormatSectionTitle => 'Image format';

  @override
  String get toolsPdfToImageFormatPng => 'PNG';

  @override
  String get toolsPdfToImageFormatJpeg => 'JPEG';

  @override
  String get toolsPdfToImageFormatWebp => 'WebP';

  @override
  String get toolsPdfToImageFormatHelper =>
      'PNG keeps every detail but produces larger files. JPEG and WebP are smaller thanks to the quality setting.';

  @override
  String get toolsPdfToImageColorSectionTitle => 'Colour mode';

  @override
  String get toolsPdfToImageColorModeColor => 'Colour';

  @override
  String get toolsPdfToImageColorModeGreyscale => 'Greyscale';

  @override
  String get toolsPdfToImageResolutionSectionTitle => 'Resolution';

  @override
  String toolsPdfToImageDpiValue(int dpi) {
    return '$dpi DPI';
  }

  @override
  String get toolsPdfToImageDpiLabel => 'Resolution (DPI)';

  @override
  String get toolsPdfToImageDpiHelper =>
      'Higher resolutions look sharper but take longer and use more disk space.';

  @override
  String get toolsPdfToImageQualityLabel => 'Quality';

  @override
  String get toolsPdfToImageQualityHelper =>
      'Applies to JPEG and WebP only. PNG is always lossless.';

  @override
  String get toolsPdfToImagePagesSectionTitle => 'Pages to convert';

  @override
  String get toolsPdfToImageScopeAll => 'All pages';

  @override
  String get toolsPdfToImageScopeSelected => 'Selected pages';

  @override
  String get toolsPdfToImageSelectionHint => 'e.g. 1-5, 8, last';

  @override
  String get toolsPdfToImageSelectionHelper =>
      'Each selected page is written as its own image file.';

  @override
  String get toolsPdfToImageSelectionInvalid =>
      'Check the pages you want to convert.';

  @override
  String get toolsPdfToImageWarningNoFile => 'Choose a pdf file to convert.';

  @override
  String get toolsPdfToImageWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsPdfToImageWarningNoSelection =>
      'Enter the pages you want to convert.';

  @override
  String toolsPdfToImageSuccess(int count) {
    return 'Created $count image files.';
  }

  @override
  String get toolsPdfToImageFailed => 'Could not convert the PDF to images.';

  @override
  String get toolsPdfToImageButton => 'Convert to Images';

  @override
  String get toolsPdfToImageSubmitting => 'Converting…';

  @override
  String get toolsPdfToImageButtonDisabledHint =>
      'Choose a file and an output location to continue.';

  @override
  String get toolsImageToPdfIntro =>
      'Combine images into a single PDF document.';

  @override
  String get toolsImageToPdfSourceSectionTitle => 'Images';

  @override
  String get toolsImageToPdfNoImagesDescription =>
      'Add one or more images to combine them into a PDF.';

  @override
  String get toolsImageToPdfViewModeLabel => 'View mode';

  @override
  String get toolsImageToPdfViewModeList => 'List';

  @override
  String get toolsImageToPdfViewModeGrid => 'Grid';

  @override
  String get toolsImageToPdfPageSetupSectionTitle => 'Page setup';

  @override
  String get toolsImageToPdfPageSizeLabel => 'Page size';

  @override
  String get toolsImageToPdfPageSizeAuto => 'Auto';

  @override
  String get toolsImageToPdfPageSizeA4 => 'A4';

  @override
  String get toolsImageToPdfPageSizeLetter => 'Letter';

  @override
  String get toolsImageToPdfPageSizeHelper =>
      'Auto sizes every page to match its image. A4 and Letter give every page the same size.';

  @override
  String get toolsImageToPdfOrientationLabel => 'Orientation';

  @override
  String get toolsImageToPdfOrientationAuto => 'Auto';

  @override
  String get toolsImageToPdfOrientationPortrait => 'Portrait';

  @override
  String get toolsImageToPdfOrientationLandscape => 'Landscape';

  @override
  String get toolsImageToPdfOrientationHelper =>
      'Auto turns each page to match its image. Portrait and landscape force the same direction for every page.';

  @override
  String get toolsImageToPdfFitLabel => 'Image fit';

  @override
  String get toolsImageToPdfFitContain => 'Fit page';

  @override
  String get toolsImageToPdfFitCover => 'Fill page';

  @override
  String get toolsImageToPdfFitStretch => 'Stretch';

  @override
  String get toolsImageToPdfFitHelper =>
      'Fit page keeps the whole image visible, fill page crops it, and stretch distorts it to fill the page.';

  @override
  String get toolsImageToPdfWarningNoImages =>
      'Add at least one image to convert.';

  @override
  String get toolsImageToPdfWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsImageToPdfWarningNoFileName => 'Enter an output file name.';

  @override
  String toolsImageToPdfSuccess(int count) {
    return 'Created a PDF from $count images.';
  }

  @override
  String get toolsImageToPdfFailed => 'Could not convert the images to a PDF.';

  @override
  String get toolsImageToPdfButton => 'Create PDF';

  @override
  String get toolsImageToPdfSubmitting => 'Creating…';

  @override
  String get toolsImageToPdfButtonDisabledHint =>
      'Add images and choose an output location to continue.';

  @override
  String get toolsProtectIntro =>
      'Add a password and choose what viewers are allowed to do.';

  @override
  String get toolsProtectSourceSectionTitle => 'Source PDF';

  @override
  String get toolsProtectAlreadyProtectedDescription =>
      'Choose a PDF that is not password protected yet.';

  @override
  String get toolsProtectPasswordSectionTitle => 'Passwords';

  @override
  String get toolsProtectUserPasswordLabel => 'Password to open';

  @override
  String get toolsProtectUserPasswordHelper =>
      'Leave empty to let anyone open the document, while the permissions below still apply.';

  @override
  String get toolsProtectOwnerPasswordLabel => 'Owner password';

  @override
  String get toolsProtectOwnerPasswordHelper =>
      'Optional. Leave empty and a random owner password is generated, so nobody can lift the restrictions.';

  @override
  String get toolsProtectSecuritySectionTitle => 'Protection';

  @override
  String get toolsProtectEncryptionLabel => 'Encryption';

  @override
  String get toolsProtectEncryptionAes256 => 'AES-256';

  @override
  String get toolsProtectEncryptionAes128 => 'AES-128';

  @override
  String get toolsProtectEncryptionRc4 => 'RC4-128';

  @override
  String get toolsProtectEncryptionHelper =>
      'AES-256 is what every current reader supports. Choose an older level only for software that cannot manage it.';

  @override
  String get toolsProtectPermissionsLabel => 'Allow';

  @override
  String get toolsProtectPermissionsAll => 'Everything';

  @override
  String get toolsProtectPermissionsReadOnly => 'Printing';

  @override
  String get toolsProtectPermissionsNone => 'Nothing';

  @override
  String get toolsProtectPermissionsHelper =>
      'Permissions are enforced by the viewer, not by the file. Anyone holding the owner password is unaffected.';

  @override
  String get toolsProtectWarningNoFile => 'Choose a pdf file to protect.';

  @override
  String get toolsProtectWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsProtectWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsProtectWarningNoProtection =>
      'Choose a password or restrict what viewers can do.';

  @override
  String get toolsProtectWarningPasswordsMatch =>
      'The two passwords are the same. Use different ones, or leave the owner password empty.';

  @override
  String get toolsProtectAlreadyEncrypted =>
      'That document is already protected. Remove its password first.';

  @override
  String get toolsProtectSuccess => 'PDF protected successfully.';

  @override
  String get toolsProtectFailed => 'Could not protect the PDF.';

  @override
  String get toolsProtectButton => 'Protect PDF';

  @override
  String get toolsProtectSubmitting => 'Protecting…';

  @override
  String get toolsProtectButtonDisabledHint =>
      'Choose a file and an output location to continue.';

  @override
  String get toolsUnlockIntro =>
      'Remove the password and the restrictions from a protected PDF.';

  @override
  String get toolsUnlockSourceSectionTitle => 'Source PDF';

  @override
  String get toolsUnlockAlreadyProtectedDescription =>
      'Choose a PDF that is password protected.';

  @override
  String get toolsUnlockPasswordSectionTitle => 'Password';

  @override
  String get toolsUnlockPasswordLabel => 'Password';

  @override
  String get toolsUnlockPasswordHelper =>
      'Leave empty for documents that are restricted but open without a password.';

  @override
  String get toolsUnlockWarningNoFile => 'Choose a pdf file to unlock.';

  @override
  String get toolsUnlockWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsUnlockWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsUnlockWrongPassword =>
      'That password does not open this document.';

  @override
  String get toolsUnlockNotEncrypted =>
      'That document is not password protected.';

  @override
  String get toolsUnlockSuccess => 'PDF unlocked successfully.';

  @override
  String get toolsUnlockFailed => 'Could not unlock the PDF.';

  @override
  String get toolsUnlockButton => 'Unlock PDF';

  @override
  String get toolsUnlockSubmitting => 'Unlocking…';

  @override
  String get toolsUnlockButtonDisabledHint =>
      'Choose a file and an output location to continue.';

  @override
  String get toolsCompressButtonDisabledHint =>
      'Choose a file and an output location to continue.';

  @override
  String get toolsCompressIntro =>
      'Reduce the file size of a PDF while keeping its quality.';

  @override
  String get toolsCompressSourceSectionTitle => 'Source PDF';

  @override
  String get toolsCompressSourceDescription => 'Choose a PDF to compress.';

  @override
  String get toolsCompressQualitySectionTitle => 'Quality';

  @override
  String get toolsCompressQualityLabel => 'Quality';

  @override
  String get toolsCompressQualityHelper =>
      'A lower quality compresses more. Text stays sharp either way.';

  @override
  String get toolsCompressWarningNoFile => 'Choose a pdf file to compress.';

  @override
  String get toolsCompressWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsCompressWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsCompressEncrypted =>
      'Password protected PDFs cannot be compressed.';

  @override
  String get toolsCompressSuccess => 'PDF compressed successfully.';

  @override
  String get toolsCompressFailed => 'Could not compress the PDF.';

  @override
  String get toolsCompressButton => 'Compress PDF';

  @override
  String get toolsCompressSubmitting => 'Compressing…';

  @override
  String get toolsWatermarkIntro =>
      'Stamp text or an image over the pages of a PDF.';

  @override
  String get toolsWatermarkSourceSectionTitle => 'Source PDF';

  @override
  String get toolsWatermarkSourceDescription => 'Choose a PDF to watermark.';

  @override
  String get toolsWatermarkTypeSectionTitle => 'Watermark';

  @override
  String get toolsWatermarkTypeText => 'Text';

  @override
  String get toolsWatermarkTypeImage => 'Image';

  @override
  String get toolsWatermarkTextLabel => 'Watermark text';

  @override
  String get toolsWatermarkTextHint => 'e.g. CONFIDENTIAL';

  @override
  String get toolsWatermarkFontLabel => 'Font';

  @override
  String get toolsWatermarkFontDefault => 'Default';

  @override
  String get toolsWatermarkFontSizeLabel => 'Font size';

  @override
  String get toolsWatermarkColorLabel => 'Color';

  @override
  String get toolsWatermarkColorHint => '#RRGGBB';

  @override
  String get toolsWatermarkColorInvalid => 'Enter a color like #808080.';

  @override
  String get toolsWatermarkImageDescription =>
      'Choose an image to stamp on the pages.';

  @override
  String get toolsWatermarkImageChoose => 'Choose image';

  @override
  String get toolsWatermarkImageReplace => 'Replace';

  @override
  String get toolsWatermarkImageRemove => 'Remove';

  @override
  String get toolsWatermarkImageWidthLabel => 'Image width';

  @override
  String get toolsWatermarkImageWidthHelper =>
      'Percentage of the page width the image covers.';

  @override
  String get toolsWatermarkStyleSectionTitle => 'Layout and style';

  @override
  String get toolsWatermarkOpacityLabel => 'Opacity';

  @override
  String get toolsWatermarkRotationLabel => 'Rotation';

  @override
  String get toolsWatermarkRotationHelper =>
      'Degrees. Negative values tilt the watermark upwards.';

  @override
  String get toolsWatermarkPositionLabel => 'Position';

  @override
  String get toolsWatermarkPositionCenter => 'Center';

  @override
  String get toolsWatermarkPositionTopLeft => 'Top left';

  @override
  String get toolsWatermarkPositionTopRight => 'Top right';

  @override
  String get toolsWatermarkPositionBottomLeft => 'Bottom left';

  @override
  String get toolsWatermarkPositionBottomRight => 'Bottom right';

  @override
  String get toolsWatermarkOffsetXLabel => 'X offset';

  @override
  String get toolsWatermarkOffsetYLabel => 'Y offset';

  @override
  String get toolsWatermarkOffsetHelper =>
      'Shift the watermark from its anchor, in PDF points.';

  @override
  String get toolsWatermarkLayerLabel => 'Layer';

  @override
  String get toolsWatermarkLayerForeground => 'On top';

  @override
  String get toolsWatermarkLayerBackground => 'Behind';

  @override
  String get toolsWatermarkPagesSectionTitle => 'Pages to mark';

  @override
  String get toolsWatermarkScopeAll => 'All pages';

  @override
  String get toolsWatermarkScopeSelected => 'Selected pages';

  @override
  String get toolsWatermarkSelectionHint => 'e.g. 1-5, 8, last';

  @override
  String get toolsWatermarkSelectionHelper =>
      'Switch to selected pages to mark only part of the document.';

  @override
  String get toolsWatermarkWarningNoFile => 'Choose a pdf file to watermark.';

  @override
  String get toolsWatermarkWarningNoFolder => 'Choose an output folder.';

  @override
  String get toolsWatermarkWarningNoFileName => 'Enter an output file name.';

  @override
  String get toolsWatermarkWarningNoText => 'Enter the text to stamp.';

  @override
  String get toolsWatermarkWarningNoImage => 'Choose a watermark image.';

  @override
  String get toolsWatermarkWarningNoSelection => 'Enter the pages to mark.';

  @override
  String get toolsWatermarkWarningInvalidColor => 'Enter a color like #808080.';

  @override
  String get toolsWatermarkSelectionInvalid =>
      'That page selection could not be read.';

  @override
  String get toolsWatermarkSuccess => 'Watermark applied successfully.';

  @override
  String get toolsWatermarkFailed => 'Could not apply the watermark.';

  @override
  String get toolsWatermarkButton => 'Apply watermark';

  @override
  String get toolsWatermarkButtonDisabledHint =>
      'Choose a file, a watermark and an output location to continue.';

  @override
  String get toolsWatermarkSubmitting => 'Applying watermark…';

  @override
  String get errorFileNotFound =>
      'The file could not be found. It may have been moved or deleted.';

  @override
  String get errorFileAccessDenied =>
      'Velin doesn\'t have permission to use this file or folder.';

  @override
  String get errorFileInUse =>
      'The file is open in another program. Close it there and try again.';

  @override
  String get errorDiskFull =>
      'There isn\'t enough disk space to save the file.';

  @override
  String get errorFileSystem => 'The file couldn\'t be read or saved.';

  @override
  String get errorOutputSameAsInput =>
      'Choose a different output name. Saving over the original file isn\'t allowed.';

  @override
  String get errorUnsupportedFileType => 'This file type isn\'t supported.';

  @override
  String get errorPasswordRequired =>
      'This PDF is password-protected. Unlock it first, then try again.';

  @override
  String get errorWrongPassword => 'That password doesn\'t open this document.';

  @override
  String get errorCorruptDocument =>
      'This file is damaged or isn\'t a valid PDF.';

  @override
  String get errorUnsupportedDocumentFeature =>
      'This PDF uses a feature Velin can\'t process yet.';

  @override
  String get errorInvalidImage =>
      'One of the images couldn\'t be read. It may be damaged or in an unsupported format.';

  @override
  String get errorPageSelectionEmpty => 'Enter the pages to use.';

  @override
  String errorPageSelectionToken(String token) {
    return '\"$token\" isn\'t a valid page or range.';
  }

  @override
  String errorPageSelectionRange(String range) {
    return '\"$range\" isn\'t a valid range.';
  }

  @override
  String errorPageSelectionNumber(String number) {
    return '\"$number\" isn\'t a valid page number.';
  }

  @override
  String errorPageSelectionOutOfBounds(int page, int totalPages) {
    return 'Page $page doesn\'t exist. The document has $totalPages pages.';
  }

  @override
  String get errorNetwork =>
      'Couldn\'t connect. Check your internet connection and try again.';

  @override
  String get errorNetworkTimeout => 'The request took too long. Try again.';

  @override
  String get errorServer =>
      'The service isn\'t responding correctly. Try again later.';

  @override
  String errorDictionaryNotFound(String word) {
    return 'No definition found for \"$word\".';
  }

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get toolsOverwriteTitle => 'Replace existing file?';

  @override
  String toolsOverwriteMessage(String fileName) {
    return '\"$fileName\" already exists in this folder. Replacing it will overwrite its contents.';
  }

  @override
  String get toolsOverwriteConfirm => 'Replace';

  @override
  String get toolsTaskCancelled => 'Cancelled. Nothing was saved.';

  @override
  String get toolsTaskQueued => 'Waiting for another task to finish…';

  @override
  String get toolsTaskCancelling => 'Cancelling…';

  @override
  String toolsTaskProgress(int percent) {
    return '$percent% done';
  }

  @override
  String toolsOverwriteManyMessage(int count) {
    return '$count files with the same names already exist in this folder. Replacing them will overwrite their contents.';
  }
}
