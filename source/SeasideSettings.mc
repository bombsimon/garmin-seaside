import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;

// Menu item that steps through a fixed set of values each time it's selected.
(:on_device_settings)
class OptionMenuItem extends WatchUi.MenuItem {
    private var _propertyKey as String;
    private var _values as Array<Number>;
    private var _labels as Array<ResourceId>;

    function initialize(
        title as ResourceId,
        propertyKey as String,
        values as Array<Number>,
        labels as Array<ResourceId>
    ) {
        _propertyKey = propertyKey;
        _values = values;
        _labels = labels;

        MenuItem.initialize(title, null, propertyKey, null);
        setSubLabel(describe(getPropertyValue(propertyKey) as Number));
    }

    function selectNext() as Void {
        var nextValue = getNextValue(getPropertyValue(_propertyKey) as Number);

        Properties.setValue(_propertyKey, nextValue);
        setSubLabel(describe(nextValue));
    }

    // A value set from the phone may not be one of the options, in which case
    // the first option is next.
    function getNextValue(currentValue as Number) as Number {
        return _values[(_values.indexOf(currentValue) + 1) % _values.size()];
    }

    function describe(value as Number) as String {
        var index = _values.indexOf(value);
        if (index < 0) {
            return value.toString();
        }

        return WatchUi.loadResource(_labels[index]) as String;
    }
}

(:on_device_settings)
class BatteryMenuItem extends OptionMenuItem {
    function initialize() {
        OptionMenuItem.initialize(
            Rez.Strings.ShowBatteryMenuTitle,
            "ShowBatteryThreshold",
            [0, 10, 20, 30, 50, 100] as Array<Number>,
            [] as Array<ResourceId>
        );
    }

    function describe(value as Number) as String {
        if (value <= 0) {
            return WatchUi.loadResource(Rez.Strings.ShowBatteryNever) as String;
        }

        if (value >= 100) {
            return WatchUi.loadResource(Rez.Strings.ShowBatteryAlways) as String;
        }

        return Lang.format(WatchUi.loadResource(Rez.Strings.ShowBatteryBelow) as String, [value]);
    }
}

(:on_device_settings)
class SeasideSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.SettingsMenuTitle});

        addItem(
            new OptionMenuItem(
                Rez.Strings.BottomInfoSettingTitle,
                "BottomInfo",
                [0, 1, 2] as Array<Number>,
                [
                    Rez.Strings.BottomInfoSettingNone,
                    Rez.Strings.BottomInfoSettingSteps,
                    Rez.Strings.BottomInfoSettingWeather,
                ] as Array<ResourceId>
            )
        );
        addItem(
            new OptionMenuItem(
                Rez.Strings.AccentColorSettingTitle,
                "AccentColor",
                [0xFFCC00, 0xFE2550, 0x25FECA] as Array<Number>,
                [
                    Rez.Strings.AccentColorSettingYellow,
                    Rez.Strings.AccentColorSettingRed,
                    Rez.Strings.AccentColorSettingMint,
                ] as Array<ResourceId>
            )
        );
        addItem(
            new OptionMenuItem(
                Rez.Strings.WeatherUnitSettingTitle,
                "WeatherUnit",
                [0, 1] as Array<Number>,
                [Rez.Strings.WeatherUnitCelsius, Rez.Strings.WeatherUnitFahrenheit] as Array<ResourceId>
            )
        );
        addItem(new BatteryMenuItem());
        addItem(
            new WatchUi.ToggleMenuItem(
                Rez.Strings.UseLargeFontTitle,
                null,
                "UseLargeFont",
                getPropertyValue("UseLargeFont") as Boolean,
                null
            )
        );
    }
}

(:on_device_settings)
class SeasideSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item instanceof OptionMenuItem) {
            item.selectNext();
        } else if (item instanceof WatchUi.ToggleMenuItem) {
            Properties.setValue(item.getId() as String, item.isEnabled());
        }

        // The system only reports changes made from the phone.
        (Application.getApp() as SeasideApp).onSettingsChanged();
    }
}
