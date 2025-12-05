class MedPCapitaChart {
  ArrayList<BubbleData> bubbles = new ArrayList<>();
  float maxMedPerPerson = 0;
  //气泡位置和半径
  ArrayList<float[]> positions = new ArrayList<>();
  BubbleData hoveredBubble = null;
  float[] hoveredPos = null;

  DataLoader dataLoader;
  UIManager ui;
  int chartX, chartY, chartW, chartH;

  MedPCapitaChart(DataLoader dl, UIManager ui, int x, int y, int w, int h) {
    this.dataLoader = dl;
    this.ui = ui;
    this.chartX = x;
    this.chartY = y;
    this.chartW = w;
    this.chartH = h;
  }

  //当年变时用，重新计算数据与布局
  void update() {
    int year = ui.getOlySelectedYear();

    bubbles.clear();
    maxMedPerPerson = 0;
    positions.clear();

    ArrayList<String> countries = dataLoader.getOlyCtyName();

    for (String country : countries) {
      int population = dataLoader.getPopulation(country, year);
      int totalMedals = dataLoader.getMedPValue(country, year);
      if (population > 0 && totalMedals > 0) {
        float medPerPerson = totalMedals / (float) population;
        if (medPerPerson > maxMedPerPerson) {
          maxMedPerPerson = medPerPerson;
        }
        MedalSummary summary = getMedalSummary(country, year);
        bubbles.add(new BubbleData(country, medPerPerson, summary));
      }
    }

    bubbles.sort((a, b) -> Float.compare(b.medPerPerson, a.medPerPerson));

    //计算气泡位置
    float centerX = chartX + chartW / 2;
    float centerY = chartY + chartH / 2;
    float padding = 8;
    float maxVisualRadius = min(chartW, chartH) * 0.1;

    ArrayList<float[]> placed = new ArrayList<>();
    for (int i = 0; i < bubbles.size(); i++) {
      BubbleData b = bubbles.get(i);
      float r = map(b.medPerPerson, 0, maxMedPerPerson, 12, maxVisualRadius);
      float cx = centerX;
      float cy = centerY;

      if (i == 0) {
        //中心气泡
        placed.add(new float[]{cx, cy, r});
      } else {
        float radius = r + padding;
        boolean found = false;
        float angle = 0;

        while (!found) {
          cx = centerX + radius * cos(angle);
          cy = centerY + radius * sin(angle);

          boolean overlap = false;
          for (float[] p : placed) {
            float dx = cx - p[0];
            float dy = cy - p[1];
            float dist = sqrt(dx * dx + dy * dy);
            if (dist < r + p[2] + padding) {
              overlap = true;
              break;
            }
          }
          if (!overlap) {
            placed.add(new float[]{cx, cy, r});
            found = true;
          } else {
            angle += PI / 12.0f;
            if (angle >= TWO_PI) {
              angle = 0;
              radius += 5;
            }
            if (radius > min(chartW, chartH)) {
              placed.add(new float[]{centerX, centerY, r});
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

    noStroke();
    fill(0);
    textAlign(LEFT, TOP);
    text("Olympic Year Selector", 20, 260);

    textAlign(LEFT, TOP);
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

    //画气泡 并记录鼠标悬浮的那个
    for (int i = 0; i < bubbles.size(); i++) {
      BubbleData b = bubbles.get(i);
      float[] pos = positions.get(i);
      drawBubble(pos[0], pos[1], pos[2], b);

      if (dist(mouseX, mouseY, pos[0], pos[1]) <= pos[2]) {
        hoveredBubble = b;
        hoveredPos = pos;
      }
    }

    //tooltip
    if (hoveredBubble != null && hoveredPos != null) {
      drawTooltip(hoveredBubble.country, hoveredBubble.medPerPerson);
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

  MedalSummary getMedalSummary(String country, int year) {
    ArrayList<MedalSummary> summaries = dataLoader.getCountryMedalSummaryByYear(year);
    for (MedalSummary m : summaries) {
      if (m.country.equals(country)) {
        return m;
      }
    }
    return new MedalSummary(country);
  }

  void drawTooltip(String country, float medPerPerson) {
    int year = ui.getOlySelectedYear();
    int population = dataLoader.getPopulation(country, year);
    int totalMedals = dataLoader.getMedPValue(country, year);

    String msg =
      "Year: " + year + "\n" +
      "Country: " + country + "\n" +
      "Total Medals: " + totalMedals + "\n" +
      "Total Population: " + population + "\n" +
      "Each Medal Shared By: " + int(population / (float) totalMedals) + "\n" +
      "Medals Per Person: " + nf(medPerPerson, 0, 7);

    //计算宽高
    String[] lines = msg.split("\n");
    float boxW = 0;
    for (String line : lines) {
      boxW = max(boxW, textWidth(line));
    }
    boxW += 20;
    float boxH = lines.length * 18 + 10;

    //背景框
    fill(255, 240);
    stroke(0);
    rect(mouseX + 10, mouseY - boxH - 10, boxW, boxH, 5);

    //文本内容
    fill(0);
    textAlign(LEFT, TOP);
    float tx = mouseX + 15;
    float ty = mouseY - boxH + 2;
    for (String line : lines) {
      text(line, tx, ty);
      ty += 18;
    }
  }

  class BubbleData {
    String country;
    float medPerPerson;
    MedalSummary summary;

    BubbleData(String country, float mpp, MedalSummary summary) {
      this.country = country;
      this.medPerPerson = mpp;
      this.summary = summary;
    }

    String getBubbleCounty() {
      return this.country;
    }
  }
}
