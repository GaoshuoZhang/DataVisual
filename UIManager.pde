import controlP5.*;
import java.util.HashSet;
import java.util.Collections;
import java.util.ArrayList;
ControlP5 cp5;

class UIManager {
  ControlP5 cp5;
  DataLoader dataLoader;

  String[] modes = {"Population", "Density", "Medal Ranking", "Medals Per Capita", "Medal Efficiency"};

  DropdownList countrySelector;
  DropdownList olyYearSelector;
  Slider yearSlider;
  Range yearRangeSlider;
  PFont cpFont;

  UIManager(ControlP5 cp5, DataLoader dataLoader) {
    this.cp5 = cp5;
    this.dataLoader = dataLoader;

    cpFont = createFont("Arial", 12);

    createButtons();
    createCountrySelector();
    createYearControls();
    updateControlsForMode(currentMode);
  }

  void createButtons() {
    for (int i = 0; i < modes.length; i++) {
      String mode = modes[i];
      cp5.addButton(mode)
        .setPosition(20, 20 + i * 40)
        .setSize(200, 30)
        .setFont(cpFont)
        .onClick(e -> {
        currentMode = mode;
        updateControlsForMode(mode);
      }
      );
    }
  }

  void createCountrySelector() {
    countrySelector = cp5.addDropdownList("Country")
      .setPosition(20, 280)
      .setSize(200, 300)
      .setFont(cpFont)
      .setBarHeight(25)
      .setItemHeight(20)
      .setOpen(false);
  }

  void createYearControls() {
    yearSlider = cp5.addSlider("Year")
      .setPosition(20, 665)
      .setSize(200, 30)
      .setFont(cpFont)
      //.setRange(1960, 2023)
      //.setValue(2000)
      .setDecimalPrecision(0)
      .setCaptionLabel("")
      .setSliderMode(Slider.FLEXIBLE)
      //.setNumberOfTickMarks(5)
      .setVisible(false);

    yearRangeSlider = cp5.addRange("YearRange")
      .setPosition(20, 665)
      .setSize(200, 30)
      .setFont(cpFont)
      .setDecimalPrecision(0)
      //.setRange(1960, 2023)
      .setCaptionLabel("")
      .setHandleSize(10)
      .setVisible(false);

    olyYearSelector = cp5.addDropdownList("Olympic Years")
      .setPosition(20, 280)
      .setSize(200, 300)
      .setFont(cpFont)
      .setBarHeight(25)
      .setItemHeight(20)
      .setOpen(false);
  }

  void updateControlsForMode(String mode) {
    //获取年份数据
    ArrayList<Integer> years;
    ArrayList<String> countries;

    if (mode.equals("Population") || mode.equals("Density")) {
      countries = dataLoader.getCtyName();
      years = dataLoader.getPopYear();

      olyYearSelector.setVisible(false);
      if (mode.equals("Population")) {
        yearSlider.setVisible(false);
        //yearRangeSlider.setVisible(true);

        if (!years.isEmpty()) {
          int minYear = years.get(0);
          int maxYear = years.get(years.size() - 1);
          yearRangeSlider.setRange(minYear, maxYear);
          yearRangeSlider.setLowValue(minYear);
          yearRangeSlider.setHighValue(maxYear);
        }
      } else { //Density
        yearRangeSlider.setVisible(false);
        yearSlider.setVisible(true);

        if (!years.isEmpty()) {
          int minYear = years.get(0);
          int maxYear = years.get(years.size() - 1);
          yearSlider.setRange(minYear, maxYear);
          yearSlider.setValue(minYear);
        }
      }
    } else { //Medal Ranking 或 Medal PC 或 Effi
      countries = dataLoader.getOlyCtyName();
      years = dataLoader.getOlyYear();

      yearRangeSlider.setVisible(false);
      yearSlider.setVisible(false);
      olyYearSelector.setVisible(true);
      if (!years.isEmpty()) {
        String[] olyYears = new String[years.size()];
        for (int i = 0; i<years.size(); i++) {
          olyYears[i] = str(years.get(i));
        }
        olyYearSelector.clear();
        olyYearSelector.addItems(olyYears);
        //println(olyYearSelector.getStringValue());
        //int minYear = years.get(0);
        //int maxYear = years.get(years.size() - 1);
        //yearSlider.setRange(minYear, maxYear);
        //yearSlider.setValue(minYear);
        //println(years);
      }
    }

    //国家选择器
    countrySelector.clear();
    Collections.sort(countries);
    for (String country : countries) {
      countrySelector.addItem(country, country);
    }
    //countrySelector.setLabel("Select a Country");
  }

  String getSelectedCountry() {
    return countrySelector.getCaptionLabel().getText();
  }

  int getSelectedYear() {
    return int(yearSlider.getValue());
  }

  int getOlySelectedYear() {
    return int(olyYearSelector.getCaptionLabel().getText());
  }

  int getYearRangeStart() {
    return int(yearRangeSlider.getLowValue());
  }

  int getYearRangeEnd() {
    return int(yearRangeSlider.getHighValue());
  }

  void setSelectedButton(int selected) {
    for (int i = 0; i < modes.length; i++) {
      Button b = cp5.get(Button.class, modes[i]);
      if (b != null) {
        if (i == selected) {
          b.setColorBackground(color(0, 116, 217)); //天绿色
        } else {
          b.setColorBackground(color(0, 45, 90)); //深蓝色
        }
      }
    }
  }
}
