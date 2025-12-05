class PopulationChart {
  DataLoader dataLoader;
  UIManager uiManager;

  int hoverYear = -1;
  int hoverPopulation = -1;

  PopulationChart(DataLoader dataLoader, UIManager uiManager) {
    this.dataLoader = dataLoader;
    this.uiManager = uiManager;
  }

  void draw(int x, int y, int w, int h) {
    String country = uiManager.getSelectedCountry();
    int startYear = uiManager.getYearRangeStart();
    int endYear = uiManager.getYearRangeEnd();
    //背景
    fill(255);
    noStroke();
    rect(x, y, w, h);
    if (country == null || country.equals("Country")) {
      fill(0);
      textAlign(LEFT, TOP);
      text("Please Select a Country", 20, 265);
      uiManager.yearRangeSlider.setVisible(false);
      return;
    }
    if (country != null) {
      uiManager.yearRangeSlider.setVisible(true);
      stroke(240, 100, 100);
      strokeWeight(2);
      textAlign(LEFT, TOP);
      line(20, 610, 70, 610);
      fill(240, 100, 100);
      text("Line: Growth Rate %", 80, 605);

      fill(100, 150, 240, 180);
      noStroke();
      rect(20, 630,50,10);
      text("Bar: Population", 80, 630);
      
      fill(0);
      text("Year (Slidable)", 20, 650);
    }

    HashMap<Integer, Integer> populationData = getPopulationData(country, startYear, endYear);
    HashMap<Integer, Float> growthRateData = getGrowthRateData(country, startYear, endYear);

    int yearCount = endYear - startYear + 1;
    if (yearCount <= 0) return;

    int maxPopulation = 1;
    float maxGrowth = 0;
    for (int year = startYear; year <= endYear; year++) {
      int pop = populationData.getOrDefault(year, -1);
      float rate = growthRateData.getOrDefault(year, 0.0f);
      if (pop >= 0) maxPopulation = max(maxPopulation, pop);
      maxGrowth = max(maxGrowth, abs(rate));
    }

    int marginLeft = 100;
    int marginBottom = 40;
    int marginTop = 40;
    int marginRight = 70;

    int chartWidth = w - marginLeft - marginRight;
    int chartHeight = h - marginTop - marginBottom;
    float barWidth = chartWidth / (float) yearCount;



    //坐标轴
    stroke(0);
    line(x + marginLeft, y + marginTop, x + marginLeft, y + marginTop + chartHeight);
    line(x + marginLeft, y + marginTop + chartHeight, x + marginLeft + chartWidth, y + marginTop + chartHeight);

    //Y轴刻度人口
    fill(0);
    textAlign(RIGHT, CENTER);
    for (int i = 0; i <= 5; i++) {
      float proportion = i / 5.0f;
      float val = maxPopulation * proportion;
      float yPos = y + marginTop + chartHeight - (proportion * chartHeight);
      text(nfc((int)val), x + marginLeft - 10, yPos);
      stroke(220);
      line(x + marginLeft, yPos, x + marginLeft + chartWidth, yPos);
    }

    //右侧增长率刻度
    float centerY = y + marginTop + chartHeight / 2;
    stroke(0);
    line(x + marginLeft, centerY, x + marginLeft + chartWidth, centerY); //0%
    textAlign(LEFT, CENTER);
    for (int i = -5; i <= 5; i++) {
      float rate = maxGrowth * i / 5;
      float yOffset = (rate / maxGrowth) * (chartHeight / 2);
      float yPos = centerY - yOffset;
      text(nf(rate, 1, 1) + "%", x + marginLeft + chartWidth + 5, yPos);
    }

    //柱状图
    fill(100, 150, 240, 180);
    noStroke();
    hoverYear = -1;
    hoverPopulation = -1;
    float hoverX = 0;
    float hoverY = 0;
    for (int i = 0; i < yearCount; i++) {
      int year = startYear + i;
      int pop = populationData.getOrDefault(year, -1);
      if (pop < 0) continue;
      float barHeight = (pop / (float) maxPopulation) * chartHeight;
      float bx = x + marginLeft + i * barWidth;
      float by = y + marginTop + chartHeight - barHeight;
      rect(bx, by, barWidth * 0.8f, barHeight);

      //检测鼠标悬浮
      if (mouseX >= bx && mouseX <= bx + barWidth * 0.8f &&
        mouseY >= by && mouseY <= by + barHeight) {
        hoverYear = year;
        hoverPopulation = pop;
        hoverX = mouseX;
        hoverY = mouseY;
      }
    }

    //折线
    stroke(240, 100, 100);
    strokeWeight(2);
    noFill();
    for (int i = 1; i < yearCount - 1; i++) {
      int y1 = startYear + i;
      int y2 = y1 + 1;
      if (!growthRateData.containsKey(y1) || !growthRateData.containsKey(y2)) continue;
      float r1 = growthRateData.get(y1);
      float r2 = growthRateData.get(y2);
      float x1 = x + marginLeft + i * barWidth + barWidth * 0.4f;
      float x2 = x + marginLeft + (i + 1) * barWidth + barWidth * 0.4f;
      float y1p = centerY - (r1 / maxGrowth) * (chartHeight / 2);
      float y2p = centerY - (r2 / maxGrowth) * (chartHeight / 2);
      line(x1, y1p, x2, y2p);
    }

    //X轴年份标记
    fill(0);
    textAlign(CENTER, TOP);
    int labelInterval = 1;
    if (yearCount > 60) {
      labelInterval = 5;
    } else if (yearCount > 40) {
      labelInterval = 3;
    } else if (yearCount > 20) {
      labelInterval = 2;
    }
    for (int i = 0; i < yearCount; i++) {
      int year = startYear + i;
      if (year % labelInterval != 0) continue;
      float tx = x + marginLeft + i * barWidth + barWidth * 0.4f;
      float ty = y + marginTop + chartHeight + 5;
      text(str(year), tx, ty);
    }

    //标题
    fill(0);
    textAlign(LEFT, TOP);
    text("Population and Growth Rate: " + country, x + 10, y + 5);

    //tooltip
    if (hoverYear != -1) {
      String tooltipText = "Year: " + hoverYear + "\nPopulation: " + nfc(hoverPopulation) +"\nGrowth Rate: "+nf(growthRateData.get(hoverYear), 0, 2) +"%";
      fill(255, 255, 210);
      stroke(0);
      rectMode(CORNER);

      float padding = 6;
      float tw = textWidth(tooltipText) + padding * 2;
      float th = 50 + padding * 2;

      float tx = hoverX + 15;
      float ty = hoverY + 15;

      //避免超出右边界
      if (tx + tw > x + w) tx = hoverX - tw - 15;
      //避免超出下边界
      if (ty + th > y + h) ty = hoverY - th - 15;

      rect(tx, ty, tw, th, 4);
      fill(0);
      textAlign(LEFT, TOP);
      text(tooltipText, tx + padding, ty + padding);
    }
  }

  HashMap<Integer, Integer> getPopulationData(String country, int start, int end) {
    HashMap<Integer, Integer> map = new HashMap<>();
    for (int year = start; year <= end; year++) {
      int pop = dataLoader.getPopulation(country, year);
      if (pop >= 0) map.put(year, pop);
    }
    return map;
  }

  HashMap<Integer, Float> getGrowthRateData(String country, int start, int end) {
    HashMap<Integer, Float> map = new HashMap<>();
    for (int year = start; year <= end; year++) {
      float growth = dataLoader.getPopulationGrowthRate(country, year);
      map.put(year, growth);
    }
    return map;
  }
}
