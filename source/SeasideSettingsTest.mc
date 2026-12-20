import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

(:test :on_device_settings)
function testOptionsWrapAround(logger as Test.Logger) as Boolean {
    var item = new BatteryMenuItem();

    Test.assertEqual(item.getNextValue(0), 10);
    Test.assertEqual(item.getNextValue(50), 100);
    Test.assertEqual(item.getNextValue(100), 0);

    return true;
}

(:test :on_device_settings)
function testUnknownValueContinuesWithFirstOption(logger as Test.Logger) as Boolean {
    var item = new BatteryMenuItem();

    Test.assertEqual(item.getNextValue(15), 0);
    Test.assertEqual(item.describe(15), "15% or less");

    return true;
}

(:test :on_device_settings)
function testEverySettingCanBeChangedFromTheMenu(logger as Test.Logger) as Boolean {
    var menu = new SeasideSettingsMenu();
    var delegate = new SeasideSettingsDelegate();
    var optionCounts = {
        "BottomInfo"           => 3,
        "AccentColor"          => 3,
        "WeatherUnit"          => 2,
        "ShowBatteryThreshold" => 6,
    };
    var propertyKeys = optionCounts.keys() as Array<String>;

    for (var i = 0; i < propertyKeys.size(); i++) {
        var propertyKey = propertyKeys[i];
        var item = menu.getItem(menu.findItemById(propertyKey)) as WatchUi.MenuItem;
        var initialValue = Properties.getValue(propertyKey);

        delegate.onSelect(item);
        Test.assertNotEqual(Properties.getValue(propertyKey), initialValue);

        for (var selection = 1; selection < (optionCounts[propertyKey] as Number); selection++) {
            delegate.onSelect(item);
        }

        Test.assertEqual(Properties.getValue(propertyKey), initialValue);
    }

    return true;
}

(:test :on_device_settings)
function testLargeFontFollowsToggle(logger as Test.Logger) as Boolean {
    var menu = new SeasideSettingsMenu();
    var delegate = new SeasideSettingsDelegate();
    var item = menu.getItem(menu.findItemById("UseLargeFont")) as WatchUi.ToggleMenuItem;
    var initialValue = Properties.getValue("UseLargeFont") as Boolean;

    item.setEnabled(!initialValue);
    delegate.onSelect(item);
    Test.assertEqual(Properties.getValue("UseLargeFont"), !initialValue);

    item.setEnabled(initialValue);
    delegate.onSelect(item);
    Test.assertEqual(Properties.getValue("UseLargeFont"), initialValue);

    return true;
}
