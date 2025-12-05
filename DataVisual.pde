import java.util.HashSet;
DataLoader dataLoader;
UIManager uiManager;
PopulationChart popChart;
MedRankChart medRank;
MedPCapitaChart medPCChart;
DensityMap densityMap;
MedEffiChart medEffiChart;
int lastSelectedYear = -1;
String currentMode = "Population";

void setup() {
  size(1280, 720);
  cp5 = new ControlP5(this);
  dataLoader = new DataLoader();
  dataLoader.loadNocMapping();
  dataLoader.loadPopulationData();
  dataLoader.loadCountryStats();
  dataLoader.loadOlympicData();
  uiManager = new UIManager(cp5, dataLoader);
  popChart = new PopulationChart(dataLoader, uiManager);
  medRank = new MedRankChart(dataLoader, uiManager, 250, 20, 1000, 680);
  medPCChart = new MedPCapitaChart(dataLoader, uiManager, 250, 20, 1000, 680);
  medEffiChart = new MedEffiChart(dataLoader, uiManager, 250, 20, 1000, 680);
  densityMap = new DensityMap(dataLoader);
}
void draw() {
  int selectedYear = uiManager.getSelectedYear();
  int olySelectedYear = uiManager.getOlySelectedYear();
  background(240);

  fill(0);
  textSize(14);
  //text("Debug\nMode: " + currentMode + "\nCountry: " + uiManager.getSelectedCountry() + "\nYear: " + uiManager.getSelectedYear(), 20, 360);


  if (currentMode.equals("Population")) {
    popChart.draw(250, 20, 1000, 680);
    medRank.medalRangeSlider.setVisible(false);
    uiManager.countrySelector.setVisible(true);
    uiManager.setSelectedButton(0);
    textAlign(LEFT, TOP);
    fill(0);
    text("\nDescription: "+
      "\nThis bar chart + line graph \nplots the population change of the \nselected country. \nThe bar chart shows the population \nnumber by year, and the \nline chart shows the percentage \nchange in the current year's population \ncompared to the previous year."
      , 20, 300);
  } else if (currentMode.equals("Medal Ranking")) {
    medRank.draw(250, 20, 1000, 680);
    medRank.medalRangeSlider.setVisible(true);
    uiManager.countrySelector.setVisible(false);
    uiManager.setSelectedButton(2);
    textAlign(LEFT, TOP);
    fill(0);
    text("\nDescription: "+
      "\nThis bar chart plots the medal rankings \nby country for the selected Olympic \nyear, with the bars stacked by \nathlete gender and medal color."
      , 20, 300);
  } else if (currentMode.equals("Medals Per Capita")) {
    uiManager.countrySelector.setVisible(false);
    medRank.medalRangeSlider.setVisible(false);
    uiManager.setSelectedButton(3);
    textAlign(LEFT, TOP);
    text("\nDescription: "+
      "\nThis bubble chart plots the number of \nmedals per capita in the selected \nOlympic year. The higher the number \nof medals per capita, the larger \nthe bubble. The pie chart in \nthe bubble plots the proportion \nof the color of medals won by \nthe country in that year."
      , 20, 300);
    if (olySelectedYear != lastSelectedYear) {
      medPCChart.update();
      medEffiChart.update();
      lastSelectedYear = olySelectedYear;
    }
    medPCChart.draw();
  } else if (currentMode.equals("Density")) {
    uiManager.countrySelector.setVisible(false);
    medRank.medalRangeSlider.setVisible(false);
    uiManager.setSelectedButton(1);
    textAlign(LEFT, TOP);
    text("\nDescription: "+
      "\nThis map plots population density \n(population/country area) by year \nfor countries around the world. \nGreen represents low density \nand orange represents high density."
      , 20, 300);
    densityMap.draw(uiManager.getSelectedYear(), 250, 100, 1000, 600);
  } else if (currentMode.equals("Medal Efficiency")) {
    uiManager.countrySelector.setVisible(false);
    medRank.medalRangeSlider.setVisible(false);
    uiManager.setSelectedButton(4);
    textAlign(LEFT, TOP);
    text("\nDescription: "+
      "\nThis bubble chart plots the \nmedal efficiency \n(medals number/team) \nof national teams in the selected \nOlympic years. \nThe higher the efficiency, \nthe larger the bubble. \nThe pie charts in the bubbles \nplot the proportion of medal colors."
      , 20, 300);
    if (olySelectedYear != lastSelectedYear) {
      medPCChart.update();
      medEffiChart.update();
      lastSelectedYear = olySelectedYear;
    }
    medEffiChart.draw();
  }
}
