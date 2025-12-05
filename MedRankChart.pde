import controlP5.*;

class MedRankChart {
  DataLoader dataLoader;
  UIManager uiManager;
  Range medalRangeSlider;

  int hoverIndex = -1;

  int chartX, chartY, chartW, chartH;

  MedRankChart(DataLoader dl, UIManager ui, int x, int y, int w, int h) {
    this.dataLoader = dl;
    this.uiManager = ui;

    this.chartX = x;
    this.chartY = y;
    this.chartW = w;
    this.chartH = h;

    //排名范围滑块
    medalRangeSlider = cp5.addRange("medalRange")
      .setPosition(x + 60, y + h - 40)
      .setSize(w - 120, 20)
      .setRange(1, 50)
      .setRangeValues(1, 10)
      .setDecimalPrecision(0)
      .setLabel("Medal Rank Range");
  }

  int getStartRank() {
    return int(medalRangeSlider.getLowValue());
  }

  int getEndRank() {
    return int(medalRangeSlider.getHighValue());
  }

  void draw(int x, int y, int w, int h) {
    fill(0);
    textAlign(LEFT, TOP);
    text("Olympic Year Selector", 20, 260);
    //背景
    fill(255);
    noStroke();
    rect(x, y, w, h);
    
    
    textAlign(LEFT, TOP);
    noStroke();
    fill(100, 150, 240);
    rect(20, 600, 50, 10);
    fill(0);
    text("Men's Medals", 80, 600);

    fill(255, 100, 180);
    rect(20, 620, 50, 10);
    fill(0);
    text("Women's Medals", 80, 620);

    fill(255, 215, 0);
    rect(20, 640, 50, 10);
    fill(0);
    text("Gold Medals", 80, 640);

    fill(192, 192, 192);
    rect(20, 660, 50, 10);
    fill(0);
    text("Silver Medals", 80, 660);
    
    fill(205, 127, 50);
    rect(20, 680, 50, 10);
    fill(0);
    text("Bronze Medals", 80, 680);
    
    int year = uiManager.getOlySelectedYear();
    //println(year);
    int startRank = getStartRank();
    int endRank = getEndRank();

    ArrayList<MedalSummary> summaries = dataLoader.getCountryMedalSummaryByYear(year);
    int totalCountries = summaries.size();
    if (summaries.isEmpty()) return;


    startRank = constrain(startRank, 1, totalCountries);
    endRank = constrain(endRank, startRank, totalCountries);
    int showCount = endRank - startRank + 1;

    int marginLeft = 60;
    int marginRight = 40;
    //int marginBottom = 40;
    int chartHeight = h - 60;
    int chartWidth = w - marginLeft - marginRight;

    int maxMedals = 1;
    for (int i = startRank - 1; i < endRank; i++) {
      maxMedals = max(maxMedals, summaries.get(i).getTotal());
    }


    
    //坐标轴
    strokeWeight(2);
    stroke(0);
    line(x + marginLeft, y + chartHeight, x + marginLeft + chartWidth, y + chartHeight);
    line(x + marginLeft, y + 20, x + marginLeft, y + chartHeight);

    //柱子
    float maxBarWidth = 40;
    float slotWidth = chartWidth / (float) showCount;
    float barWidth = min(slotWidth * 0.8f, maxBarWidth);
    float gap = slotWidth - barWidth;
    float halfBar = barWidth / 2;

    hoverIndex = -1;
    float barBottom = y + chartHeight;

    //奖牌颜色
    color[] medalColors = {
      color(255, 215, 0), //女金
      color(192, 192, 192), //女银
      color(205, 127, 50), //女铜
      color(255, 215, 0), //男金
      color(192, 192, 192), //男银
      color(205, 127, 50), //男铜
    };

    for (int i = 0; i < showCount; i++) {
      int index = startRank - 1 + i;
      MedalSummary m = summaries.get(index);
      float cx = x + marginLeft + i * slotWidth + gap / 2;

      //左侧性别柱
      float maleH = (m.maleCount / (float) maxMedals) * (chartHeight - 20);
      float femaleH = (m.femaleCount / (float) maxMedals) * (chartHeight - 20);
      float leftX = cx;

      float yCursor = barBottom;
      strokeWeight(1);
      fill(100, 150, 240); //男蓝
      rect(leftX, yCursor - maleH, halfBar, maleH);
      yCursor -= maleH;

      fill(255, 100, 180); //女粉
      rect(leftX, yCursor - femaleH, halfBar, femaleH);

      //奖牌柱 从下到上 女铜 女银 女金 男铜 男银 男金
      int[] values = {
        m.goldMale, m.silverMale, m.bronzeMale,
        m.goldFemale, m.silverFemale, m.bronzeFemale
      };
      float rightX = cx + halfBar;
      yCursor = barBottom;

      for (int j = 0; j < values.length; j++) {
        float hVal = (values[j] / (float) maxMedals) * (chartHeight - 20);
        fill(medalColors[j]);
        rect(rightX, yCursor - hVal, halfBar, hVal);
        yCursor -= hVal;
      }


      //鼠标悬浮
      if (mouseX >= cx && mouseX <= cx + barWidth &&
        mouseY >= yCursor && mouseY <= barBottom) {
        hoverIndex = index;
      }

      //国家名
      fill(0);
      textAlign(CENTER, TOP);
      textSize(10);
      text(m.country, cx + halfBar / 2, barBottom + 5);
    }

    //Y轴刻度
    fill(0);
    textAlign(RIGHT, CENTER);
    for (int i = 0; i <= 5; i++) {
      float val = maxMedals * i / 5.0f;
      float yPos = y + chartHeight - (val / maxMedals) * (chartHeight - 20);
      text(int(val), x + marginLeft - 5, yPos);
      stroke(220);
      line(x + marginLeft, yPos, x + marginLeft + chartWidth, yPos);
    }

    //标题
    textAlign(LEFT, TOP);
    textSize(14);
    fill(0);
    text("Top Medal-Winning Countries in " + year, x + 10, y + 5);

    //悬浮提示框
    if (hoverIndex != -1) {
      MedalSummary m = summaries.get(hoverIndex);
      String tooltip =
        m.country + "\n" +
        "M: " + m.maleCount + ", F: " + m.femaleCount + "\n" +
        "Gold: M " + m.goldMale + ", F " + m.goldFemale + "\n" +
        "Silver: M " + m.silverMale + ", F " + m.silverFemale + "\n" +
        "Bronze: M " + m.bronzeMale + ", F " + m.bronzeFemale + "\n" +
        "Total: " + m.getTotal();

      float tw = textWidth(tooltip) + 20;
      float th = 110;
      float tx = mouseX + 15;
      float ty = mouseY + 15;
      if (tx + tw > x + w) tx = mouseX - tw - 15;
      if (ty + th > y + h) ty = mouseY - th - 15;

      fill(255, 255, 220);
      stroke(0);
      rect(tx, ty, tw, th, 5);
      fill(0);
      textAlign(LEFT, TOP);
      text(tooltip, tx + 10, ty + 5);
    }
  }
}
