class DensityMap {
  JSONArray countries;
  DataLoader dataLoader;

  float maxDensity = 2000;
  //鼠标悬停的国家
  JSONObject hoveredCountry = null;  

  DensityMap(DataLoader dataLoader) {
    this.dataLoader = dataLoader;
    loadGeoJSON();
  }

  void loadGeoJSON() {
    JSONObject geo = loadJSONObject("countries.geo.json");
    countries = geo.getJSONArray("features");
  }

  void draw(int year, float x, float y, float w, float h) {
    //bg
    fill(255);
    noStroke();
    rect(250, 20, 1000, 680);
    
    //title
    fill(0);
    textAlign(LEFT, TOP);
    text("World Population Density Map", 260, 25);

    textAlign(LEFT, TOP);
    noStroke();
    fill(200, 255, 200);
    rect(20, 610, 50, 10);
    fill(0);
    text("Green: Low Density", 80, 610);
    fill(255, 60, 0);
    rect(20, 630, 50, 10);
    fill(0);
    text("Orange: High Density", 80, 630);

    fill(0);
    text("Year (Slidable)", 20, 650);

    hoveredCountry = null;

    
    pushMatrix();
    translate(x, y);


    for (int i = 0; i < countries.size(); i++) {
      JSONObject feature = countries.getJSONObject(i);
      JSONObject properties = feature.getJSONObject("properties");
      JSONObject geometry = feature.getJSONObject("geometry");

      String countryName = properties.getString("name");
      float density = dataLoader.getPopulationDensity(countryName, year);
      if (density <= 0) continue;

      float val = constrain(pow(density / maxDensity, 0.3f), 0, 1);
      int col = lerpColor(color(200, 255, 200), color(255, 60, 0), val);

      fill(col);
      stroke(100);
      strokeWeight(0.5f);

      if (isMouseInside(geometry, w, h)) {
        hoveredCountry = feature;
      }

      drawGeometry(geometry, w, h);
    }

    popMatrix();

    if (hoveredCountry != null) {
      showToolTip(hoveredCountry, year);
    }
  }

  void drawGeometry(JSONObject geometry, float w, float h) {
    String type = geometry.getString("type");

    if (type.equals("Polygon")) {
      JSONArray coords = geometry.getJSONArray("coordinates");
      drawPolygon(coords, w, h);
    } else if (type.equals("MultiPolygon")) {
      JSONArray polygons = geometry.getJSONArray("coordinates");
      for (int i = 0; i < polygons.size(); i++) {
        drawPolygon(polygons.getJSONArray(i), w, h);
      }
    }
  }

  void drawPolygon(JSONArray coords, float w, float h) {
    JSONArray ring = coords.getJSONArray(0);

    beginShape();
    for (int i = 0; i < ring.size(); i++) {
      JSONArray point = ring.getJSONArray(i);
      float lon = point.getFloat(0);
      float lat = point.getFloat(1);
      PVector pos = latLonToScreen(lat, lon, w, h);
      vertex(pos.x, pos.y);
    }
    endShape(CLOSE);
  }

  //判断鼠标位置
  boolean isMouseInside(JSONObject geometry, float w, float h) {
    PVector mouse = new PVector(mouseX-250, mouseY-100);

    String type = geometry.getString("type");

    if (type.equals("Polygon")) {
      JSONArray coords = geometry.getJSONArray("coordinates");
      return polygonContains(coords.getJSONArray(0), w, h, mouse);
    } else if (type.equals("MultiPolygon")) {
      JSONArray polygons = geometry.getJSONArray("coordinates");
      for (int i = 0; i < polygons.size(); i++) {
        if (polygonContains(polygons.getJSONArray(i).getJSONArray(0), w, h, mouse)) {
          return true;
        }
      }
    }
    return false;
  }

  //判断点是否在某个多边形内
  boolean polygonContains(JSONArray ring, float w, float h, PVector mouse) {
    int crossings = 0;
    for (int i = 0; i < ring.size(); i++) {
      JSONArray p1 = ring.getJSONArray(i);
      JSONArray p2 = ring.getJSONArray((i + 1) % ring.size());
      PVector v1 = latLonToScreen(p1.getFloat(1), p1.getFloat(0), w, h);
      PVector v2 = latLonToScreen(p2.getFloat(1), p2.getFloat(0), w, h);

      if (((v1.y > mouse.y) != (v2.y > mouse.y)) &&
        (mouse.x < (v2.x - v1.x) * (mouse.y - v1.y) / (v2.y - v1.y) + v1.x)) {
        crossings++;
      }
    }
    return (crossings % 2 == 1);
  }

  //tooltip
  void showToolTip(JSONObject feature, int year) {
    JSONObject props = feature.getJSONObject("properties");
    String name = props.getString("name");

    int population = dataLoader.getPopulation(name, year);
    float area = dataLoader.getLandAreaByCountry(name);
    float fertilityRate = dataLoader.getFertilityRateByCountry(name);
    float density = population / area;
    int medianAge = int(dataLoader.getMedianAgeByCountry(name));

    String tip = "Year: " + year +
      "\nCountry: " + name +
      "\nPopulation: " + population +
      "\nArea: " + int(area) + " km²" +
      "\nFertility Rate: "+ nf(fertilityRate, 0, 2) +
      "\nMedian Age: " + medianAge + " Years" +
      "\nDensity: " + nf(density, 0, 2) + " /km²";

    float boxW = textWidth(tip) + 20;
    float boxH = 130;
    float mx = mouseX;
    float my = mouseY;

    //如果tooltip超出右/下边界则向左/上偏移
    if (mx + boxW + 10 > width) {
      mx = width - boxW - 10;
    } else {
      mx += 10;
    }

    if (my + boxH + 10 > height) {
      my = height - boxH - 10;
    } else {
      my += 10;
    }

    fill(255, 255, 210);
    stroke(0);
    rect(mx, my, boxW, boxH, 4);

    fill(0);
    textAlign(PConstants.LEFT, PConstants.TOP);
    text(tip, mx + 5, my + 5);
  }


  PVector latLonToScreen(float lat, float lon, float w, float h) {
    float sx = map(lon, -180, 180, 0, w);
    float sy = map(lat, 90, -90, 0, h);
    return new PVector(sx, sy);
  }
}
