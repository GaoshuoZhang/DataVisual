class MedEffiChart {
  ArrayList<BubbleData> bubbles = new ArrayList<>();
  float maxMedEfficiency = 0;
  ArrayList<float[]> positions = new ArrayList<>();
  BubbleData hoveredBubble = null;
  float[] hoveredPos = null;

  DataLoader dataLoader;
  UIManager ui;
  int chartX, chartY, chartW, chartH;

  MedEffiChart(DataLoader dl, UIManager ui, int x, int y, int w, int h) {
    this.dataLoader = dl;
    this.ui = ui;
    this.chartX = x;
    this.chartY = y;
    this.chartW = w;
    this.chartH = h;
  }

  void update() {
    int year = ui.getOlySelectedYear();

    bubbles.clear();
    maxMedEfficiency = 0;
    positions.clear();

    ArrayList<String> countries = dataLoader.getOlyCtyName();

    for (String country : countries) {
      //队员数
      int athletes = dataLoader.getTeamMemberCount(country, year);  
      int totalMedals = dataLoader.getMedPValue(country, year);

      if (athletes > 0 && totalMedals > 0) {
        float efficiency = totalMedals / (float) athletes;
        if (efficiency > maxMedEfficiency) {
          maxMedEfficiency = efficiency;
        }
        MedalSummary summary = getMedalSummary(country, year);
        bubbles.add(new BubbleData(country, efficiency, summary));
      }
    }

    bubbles.sort((a, b) -> Float.compare(b.efficiency, a.efficiency));

    //计算气泡位置
    float centerX = chartX + chartW / 2;
    float centerY = chartY + chartH / 2;
    float padding = 8;
    float maxVisualRadius = min(chartW, chartH) * 0.1;

    ArrayList<float[]> placed = new ArrayList<>();
    for (int i = 0; i < bubbles.size(); i++) {
      BubbleData b = bubbles.get(i);
      float r = map(b.efficiency, 0, maxMedEfficiency, 4, maxVisualRadius);
      float cx = centerX;
      float cy = centerY;

      if (i == 0) {
        placed.add(new float[]{cx, cy, r});
      } else {
        float radius = r + padding;
        boolean found = false;
        float angle = 0;

        while (!found) {
          cx = centerX + radius * cos(angle);
          cy = centerY + radius * sin(angle);

          boolean overlap = false;

          //检查是否与已有气泡重叠
          for (float[] p : placed) {
            float dx = cx - p[0];
            float dy = cy - p[1];
            float dist = sqrt(dx * dx + dy * dy);
            if (dist < r + p[2] + padding) {
              overlap = true;
              break;
            }
          }

          //检查是否在图表边界内
          boolean outOfBounds = (
            cx - r < chartX || cx + r > chartX + chartW ||
            cy - r < chartY || cy + r > chartY + chartH
            );

          if (!overlap && !outOfBounds) {
            placed.add(new float[]{cx, cy, r});
            found = true;
          } else {
            angle += PI / 12.0f;
            if (angle >= TWO_PI) {
              angle = 0;
              radius += 5;
            }

            //如果实在放不下就居中
            if (radius > min(chartW, chartH)) {
              println("toooooooo muuuuuuuuuuch!!!");
              cx = constrain(centerX, chartX + r, chartX + chartW - r);
              cy = constrain(centerY, chartY + r, chartY + chartH - r);
              placed.add(new float[]{cx, cy, r});
              found = true;
            }
          }
        }
      }

      positions.add(new float[]{cx, cy, r});
    }
  }

  void draw() {
    hoveredBubble = null;
    hoveredPos = null;

    textAlign(LEFT, TOP);
    noStroke();
    
    fill(0);
    text("Olympic Year Selector", 20, 260);
    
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

    //背景
    fill(255);
    noStroke();
    rect(chartX, chartY, chartW, chartH);

    for (int i = 0; i < bubbles.size(); i++) {
      BubbleData b = bubbles.get(i);
      float[] pos = positions.get(i);
      drawBubble(pos[0], pos[1], pos[2], b);

      if (dist(mouseX, mouseY, pos[0], pos[1]) <= pos[2]) {
        hoveredBubble = b;
        hoveredPos = pos;
      }
    }

    if (hoveredBubble != null && hoveredPos != null) {
      drawTooltip(hoveredBubble.country, hoveredBubble.efficiency);
    }
  }

  void drawBubble(float x, float y, float r, BubbleData b) {
    int total = b.summary.getTotal();
    if (total == 0) return;

    float gold = b.summary.goldMale + b.summary.goldFemale;
    float silver = b.summary.silverMale + b.summary.silverFemale;
    float bronze = b.summary.bronzeMale + b.summary.bronzeFemale;

    float angleStart = 0;
    float goldRatio = gold / total;
    float silverRatio = silver / total;
    float bronzeRatio = bronze / total;

    noStroke();

    fill(255, 215, 0);
    arc(x, y, 2 * r, 2 * r, angleStart, angleStart + TWO_PI * goldRatio);
    angleStart += TWO_PI * goldRatio;

    fill(192, 192, 192);
    arc(x, y, 2 * r, 2 * r, angleStart, angleStart + TWO_PI * silverRatio);
    angleStart += TWO_PI * silverRatio;

    fill(205, 127, 50);
    arc(x, y, 2 * r, 2 * r, angleStart, angleStart + TWO_PI * bronzeRatio);

    if (r > 25) {
      fill(0);
      textAlign(CENTER, CENTER);
      text(b.getBubbleCounty(), x, y);
    }
  }

  void drawTooltip(String country, float efficiency) {
    int year = ui.getOlySelectedYear();
    int totalMedals = dataLoader.getMedPValue(country, year);
    int teamMembers = dataLoader.getTeamMemberCount(country, year);

    String msg =
      "Year: " + year + "\n" +
      "Country: " + country + "\n" +
      "Total Medals: " + totalMedals + "\n" +
      "Team Members: " + teamMembers + "\n" +
      "Medals Per Athlete: " + nf(efficiency, 0, 4);

    String[] lines = msg.split("\n");
    float boxW = 0;
    for (String line : lines) {
      boxW = max(boxW, textWidth(line));
    }
    boxW += 20;
    float boxH = lines.length * 18 + 10;

    //不超出屏幕
    float bx = mouseX + 10;
    float by = mouseY - boxH - 10;
    if (bx + boxW > width) bx = width - boxW - 10;
    if (by < 0) by = mouseY + 10;

    fill(255, 240);
    stroke(0);
    rect(bx, by, boxW, boxH, 5);

    fill(0);
    textAlign(LEFT, TOP);
    float tx = bx + 10;
    float ty = by + 5;
    for (String line : lines) {
      text(line, tx, ty);
      ty += 18;
    }
  }

  MedalSummary getMedalSummary(String country, int year) {
    ArrayList<MedalSummary> summaries = dataLoader.getCountryMedalSummaryByYear(year);
    for (MedalSummary m : summaries) {
      if (m.country.equals(country)) {
        return m;
      }
    }
    return new MedalSummary(country);
  }

  class BubbleData {
    String country;
    float efficiency;
    MedalSummary summary;

    BubbleData(String country, float efficiency, MedalSummary summary) {
      this.country = country;
      this.efficiency = efficiency;
      this.summary = summary;
    }

    String getBubbleCounty() {
      return this.country;
    }
  }
}
