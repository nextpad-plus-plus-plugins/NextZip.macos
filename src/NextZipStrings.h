/*
 * NextZipStrings.h — IDs of every user-visible string (bead nppmac-8sv).
 *
 * Notepad++-style: code refers to strings by numeric ID only; the English text
 * lives in resources/localization/english.xml (the registry) and translations
 * in resources/localization/<stem>.xml (e.g. chinese.xml) as
 * <Item id="…" name="…"/>, looked up by NZ(id).
 * IDs are permanent once shipped — never renumber or reuse one. Groups are
 * hundreds per UI area; add new strings at the end of their group.
 */
#ifndef NEXTZIP_STRINGS_H
#define NEXTZIP_STRINGS_H

enum NZStr {
	// 10xx — panel toolbars, filter, columns
	NZS_TB_ADD            = 1001,  // Add to archive…
	NZS_TB_EXTRACT        = 1002,  // Extract…
	NZS_TB_TEST_ARCHIVE   = 1003,  // Test archive
	NZS_TB_DELETE_TRASH   = 1004,  // Delete (to Trash)
	NZS_TB_INFO_CHECKSUM  = 1005,  // Info / Checksum
	NZS_TB_REFRESH        = 1006,  // Refresh
	NZS_TB_OPEN_ARCHIVE   = 1007,  // Open archive…
	NZS_TB_UP             = 1008,  // Up
	NZS_TB_TEST           = 1009,  // Test
	NZS_TB_INFO           = 1010,  // Info
	NZS_FILTER            = 1011,  // Filter
	NZS_COL_DISK          = 1012,  // Disk
	NZS_FS_ALL_FILES      = 1013,  // All files
	NZS_FS_ARCHIVES_ONLY  = 1014,  // Archives only
	NZS_FS_EXPAND_ARCHIVES= 1015,  // Expand folders with archives
	NZS_COL_NAME          = 1021,  // Name
	NZS_COL_SIZE          = 1022,  // Size
	NZS_COL_PACKED        = 1023,  // Packed
	NZS_COL_CRC           = 1024,  // CRC
	NZS_COL_METHOD        = 1025,  // Method
	NZS_COL_MODIFIED      = 1026,  // Modified

	// 11xx — file-system pane context menu
	NZS_FS_EXTRACT_FILES  = 1101,  // Extract files…
	NZS_FS_EXTRACT_HERE   = 1102,  // Extract Here
	NZS_FS_EXTRACT_TO     = 1103,  // Extract to "%@/"
	NZS_FS_ADD_TO_NAMED   = 1104,  // Add to "%@"
	NZS_FS_CRC_SHA        = 1105,  // CRC SHA
	NZS_DEFAULT_ARCHIVE   = 1106,  // Archive  (default base name)

	// 12xx — archive pane context menu
	NZS_ARC_OPEN_EDITOR   = 1201,  // Open in Editor
	NZS_ARC_DELETE        = 1202,  // Delete from archive

	// 13xx — Add to Archive dialog
	NZS_ADD_TITLE         = 1301,  // Add to Archive
	NZS_ADD_ARCHIVE       = 1302,  // Archive:
	NZS_ADD_FORMAT        = 1303,  // Archive format:
	NZS_ADD_LEVEL         = 1304,  // Compression level:
	NZS_ADD_METHOD        = 1305,  // Compression method:
	NZS_ADD_DICT          = 1306,  // Dictionary size:
	NZS_ADD_WORD          = 1307,  // Word size:
	NZS_ADD_SOLID         = 1308,  // Solid Block size:
	NZS_ADD_THREADS       = 1309,  // Number of CPU threads:
	NZS_ADD_MEM_COMP      = 1310,  // Memory for Compressing:
	NZS_ADD_MEM_DECOMP    = 1311,  // Memory for Decompressing:
	NZS_ADD_SPLIT         = 1312,  // Split to volumes, bytes:
	NZS_ADD_PARAMS        = 1313,  // Parameters:
	NZS_ADD_UPDATE_MODE   = 1314,  // Update mode:
	NZS_PATH_MODE         = 1315,  // Path mode:
	NZS_ADD_OPTIONS       = 1316,  // Options
	NZS_ADD_SFX           = 1317,  // Create SFX archive
	NZS_ADD_SHARED        = 1318,  // Compress shared files
	NZS_ADD_DELETE_AFTER  = 1319,  // Delete files after compression
	NZS_ADD_ENCRYPTION    = 1320,  // Encryption
	NZS_ENTER_PASSWORD    = 1321,  // Enter password:
	NZS_ADD_REENTER_PW    = 1322,  // Reenter password:
	NZS_ADD_ENC_METHOD    = 1323,  // Encryption method:
	NZS_ADD_ENC_NAMES     = 1324,  // Encrypt file names
	NZS_SHOW_PASSWORD     = 1325,  // Show Password
	NZS_CANCEL            = 1326,  // Cancel
	NZS_OK                = 1327,  // OK
	NZS_PW_MISMATCH       = 1328,  // Passwords do not match
	NZS_PW_MISMATCH_INFO  = 1329,  // Re-enter the same password in both fields.
	NZS_ADD_SFX_TIP       = 1330,  // SFX archives are not supported in the macOS build
	NZS_ADD_SPLIT_HINT    = 1331,  // e.g. 100m (optional)
	NZS_ADD_PARAMS_HINT   = 1332,  // advanced, e.g. tc=off
	NZS_UPD_ADD_REPLACE   = 1333,  // Add and replace files
	NZS_UPD_UPDATE_ADD    = 1334,  // Update and add files
	NZS_UPD_FRESHEN       = 1335,  // Freshen existing files
	NZS_UPD_SYNC          = 1336,  // Synchronize files
	NZS_PATH_RELATIVE     = 1337,  // Relative pathnames
	NZS_PATH_FULL         = 1338,  // Full pathnames
	NZS_PATH_ABSOLUTE     = 1339,  // Absolute pathnames
	NZS_LEVEL_STORE       = 1340,  // 0 — Store
	NZS_LEVEL_FASTEST     = 1341,  // 1 — Fastest
	NZS_LEVEL_FAST        = 1342,  // 3 — Fast
	NZS_LEVEL_NORMAL      = 1343,  // 5 — Normal
	NZS_LEVEL_MAXIMUM     = 1344,  // 7 — Maximum
	NZS_LEVEL_ULTRA       = 1345,  // 9 — Ultra
	NZS_AUTO_STAR         = 1346,  // * auto
	NZS_NON_SOLID         = 1347,  // Non-solid
	NZS_SOLID             = 1348,  // Solid
	NZS_AUTO              = 1349,  // auto

	// 14xx — Extract dialog
	NZS_EXTRACT_TITLE     = 1401,  // Extract
	NZS_EXTRACT_TO        = 1402,  // Extract to:
	NZS_BROWSE            = 1403,  // Browse…
	NZS_EXTRACT_SUBFOLDER = 1404,  // Extract into subfolder “%@”
	NZS_PATH_NONE         = 1405,  // No pathnames
	NZS_ELIMINATE_ROOT    = 1406,  // Eliminate duplication of root folder
	NZS_OVERWRITE_ALWAYS  = 1407,  // Overwrite without prompt
	NZS_OVERWRITE_SKIP    = 1408,  // Skip existing files
	NZS_OVERWRITE_RENAME  = 1409,  // Auto rename
	NZS_OVERWRITE_MODE    = 1410,  // Overwrite mode:
	NZS_PASSWORD_LABEL    = 1411,  // Password:
	NZS_OPTIONAL          = 1412,  // optional
	NZS_CHOOSE            = 1413,  // Choose

	// 15xx — password prompt, info windows
	NZS_PW_TITLE          = 1501,  // Password
	NZS_PW_FOR_ARCHIVE    = 1502,  // Enter password for “%@”:
	NZS_PW_WRONG          = 1504,  // Incorrect password — please try again.
	NZS_INFORMATION       = 1505,  // Information
	NZS_TESTING           = 1506,  // Testing
	NZS_CHECKSUM_INFO     = 1507,  // Checksum information

	// 16xx — alerts and messages (shared controller)
	NZS_ERR_OPEN          = 1601,  // Could not open archive
	NZS_ERR_ADD           = 1602,  // Could not add to archive
	NZS_ERR_ADD_OUTER     = 1603,  // Added inside, but couldn't update the outer archive
	NZS_ERR_EXTRACT       = 1604,  // Extract failed
	NZS_ERR_SAVE_BACK     = 1605,  // Could not save back to archive
	NZS_SELECT_FILES_FIRST= 1606,  // Select one or more files or folders first.
	NZS_SFX_IGNORED       = 1607,  // SFX archives aren’t supported in the macOS build — that option was ignored.
	NZS_SPLIT_IGNORED     = 1608,  // Splitting to volumes isn’t supported yet — that value was ignored.
	NZS_OVERWRITE_ASK     = 1609,  // Overwrite existing archive?
	NZS_OVERWRITE         = 1610,  // Overwrite
	NZS_CREATED_AT        = 1611,  // Created:\n%@
	NZS_ERR_ADD_FAILED    = 1612,  // Add to Archive failed
	NZS_SELECT_ONE_ARCHIVE= 1613,  // Select a single archive file first.
	NZS_EXTRACTED_TO      = 1614,  // Extracted to:\n%@
	NZS_ERR_TEST          = 1615,  // Test failed
	NZS_TEST_REPORT       = 1616,  // Archive: %@ … (test report)
	NZS_NO_ERRORS         = 1617,  // There are no errors
	NZS_DELETE            = 1618,  // Delete
	NZS_SELECT_ITEMS_FIRST= 1619,  // Select files or folders first.
	NZS_TRASH_ASK         = 1620,  // Move %lu item(s) to the Trash?
	NZS_TRASH_INFO        = 1621,  // The selected items will be moved to the Trash.
	NZS_MOVE_TO_TRASH     = 1622,  // Move to Trash
	NZS_CHECKSUM          = 1623,  // Checksum
	NZS_SELECT_FILE_FIRST = 1624,  // Select a file or folder first.
	NZS_CHECKSUM_TOTALS   = 1625,  // Folders: %llu\nFiles:   %llu\nSize:    %llu bytes\n
	NZS_CHECKSUM_FILE     = 1626,  // \nFile: %@\n
	NZS_CHECKSUM_SINGLE   = 1627,  // \n(Select a single file to compute its checksum.)
	NZS_SELECT_ENTRIES    = 1628,  // Select entries to delete.
	NZS_ARC_DELETE_ASK    = 1629,  // Delete %lu item(s) from the archive?
	NZS_ARC_DELETE_INFO   = 1630,  // This rewrites the archive without the selected entries.
	NZS_ERR_DELETE        = 1631,  // Delete failed
	NZS_ERR_SAVE_OUTER    = 1632,  // Saved inside, but couldn't update the outer archive
	NZS_EXTRACTION_DONE   = 1634,  // Extraction complete
	NZS_TEST_PASSED       = 1635,  // Test passed
	NZS_TEST_PASSED_INFO  = 1636,  // No errors detected (CRCs OK).
	NZS_UNWRAPPED_LAYERS  = 1637,  // \n(unwrapped %lu nested layers)
	NZS_ARCHIVE_INFO      = 1638,  // Archive: %@\nFormat: %s\nItems: %zu%@
	NZS_FOLDER            = 1639,  // Folder
	NZS_ENTRY_INFO        = 1640,  // Size: %llu\nPacked: %llu\nCRC: %@\nMethod: %s\nEncrypted: %@
	NZS_YES               = 1641,  // yes
	NZS_NO                = 1642,  // no
	NZS_ABOUT_TEXT        = 1643,  // About text
	NZS_PRODUCT           = 1644,  // NextZip
	NZS_OVERWRITE_INFO    = 1645,  // %@\n\n(Adding into an existing archive is not yet supported.)

	// 17xx — standalone app menus
	NZS_MENU_ABOUT        = 1701,  // About NextZip
	NZS_MENU_SERVICES     = 1702,  // Services
	NZS_MENU_HIDE         = 1703,  // Hide NextZip
	NZS_MENU_HIDE_OTHERS  = 1704,  // Hide Others
	NZS_MENU_SHOW_ALL     = 1705,  // Show All
	NZS_MENU_QUIT         = 1706,  // Quit NextZip
	NZS_MENU_FILE         = 1707,  // File
	NZS_MENU_NEW_WINDOW   = 1708,  // New Window
	NZS_MENU_OPEN_ARCHIVE = 1709,  // Open Archive…
	NZS_MENU_OPEN_RECENT  = 1710,  // Open Recent
	NZS_MENU_CLOSE_WINDOW = 1711,  // Close Window
	NZS_MENU_EDIT         = 1712,  // Edit
	NZS_MENU_UNDO         = 1713,  // Undo
	NZS_MENU_REDO         = 1714,  // Redo
	NZS_MENU_CUT          = 1715,  // Cut
	NZS_MENU_COPY         = 1716,  // Copy
	NZS_MENU_PASTE        = 1717,  // Paste
	NZS_MENU_SELECT_ALL   = 1718,  // Select All
	NZS_MENU_WINDOW       = 1719,  // Window
	NZS_MENU_MINIMIZE     = 1720,  // Minimize
	NZS_MENU_ZOOM         = 1721,  // Zoom
	NZS_MENU_BRING_FRONT  = 1722,  // Bring All to Front
	NZS_MENU_HELP         = 1723,  // Help
	NZS_MENU_GITHUB       = 1724,  // NextZip on GitHub
	NZS_MENU_NO_RECENT    = 1725,  // (no recent archives)
	NZS_MENU_CLEAR        = 1726,  // Clear Menu

	// 18xx — standalone app delegate (Services, open panel, recents)
	NZS_SVC_EXISTS        = 1801,  // Archive already exists
	NZS_SVC_EXISTS_INFO   = 1802,  // %@\n\n(Adding into an existing archive isn't supported here.)
	NZS_SVC_CREATE_FAILED = 1803,  // Could not create archive
	NZS_SVC_ATTACH_MANUAL = 1804,  // Archive created — attach it manually
	NZS_SVC_ATTACH_INFO   = 1805,  // %@\n\nYour mail app couldn't be scripted … drag it into the new message.
	NZS_OPEN_PANEL_MSG    = 1806,  // Choose an archive to open.
	NZS_FILE_NOT_FOUND    = 1807,  // File not found

	// 19xx — plugin menu (FuncItems)
	NZS_PLUGIN_SHOW_PANEL = 1901,  // Show NextZip Archive Manager
	NZS_PLUGIN_OPEN_CURRENT = 1903, // Open Current File as Archive
	NZS_PLUGIN_PREFS      = 1904,  // NextZip Preferences…

	// 20xx — Preferences
	NZS_PREFS_TITLE       = 2001,  // NextZip Preferences
	NZS_MENU_SETTINGS     = 2002,  // Settings…
	NZS_PREFS_HIDE_MACOSX = 2003,  // Hide macOS metadata entries (__MACOSX, ._ files)
	NZS_PREFS_OVERWRITE   = 2004,  // Default overwrite mode:
	NZS_PREFS_QUICK_LEVEL = 2005,  // Quick-add compression level:
	NZS_PREFS_LANGUAGE    = 2006,  // Language:
	NZS_PREFS_LANG_AUTO   = 2007,  // Automatic (Nextpad++ / system language)
	NZS_PREFS_RELAUNCH    = 2008,  // Language changes take effect after a relaunch.
	NZS_SAVE              = 2009   // Save
};

#endif // NEXTZIP_STRINGS_H
