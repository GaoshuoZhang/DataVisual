ArrayList<OlypicData> olyDataList;
HashMap<String, CountryData> ctyDataMap;
HashMap<String, HashMap<Integer, Integer>> popDataMap;
HashMap<String, String> nocToCountryMap = new HashMap<String, String>();

class DataLoader {
  //记录所有CountryName名
  HashSet<String> olyCountryNameSet = new HashSet<String>();
  //记录人口年份
  HashSet<Integer> popYearSet = new HashSet<Integer>();
  //记录奥运年
  HashSet<Integer> olyYearSet = new HashSet<Integer>();

  DataLoader() {
    ctyDataMap = new HashMap<String, CountryData>();
    olyDataList = new ArrayList<OlypicData>();
    popDataMap = new HashMap<String, HashMap<Integer, Integer>>();
  }

  //加载人口
  void loadPopulationData() {
    Table table = loadTable("data/worldpop.csv", "header");
    for (TableRow row : table.rows()) {
      String country = row.getString(0).trim();
      HashMap<Integer, Integer> yearlyData = new HashMap<Integer, Integer>();

      for (int i = 1; i < table.getColumnCount(); i++) {
        String yearStr = table.getColumnTitle(i);
        int year = int(yearStr);
        int value = row.getInt(i);

        yearlyData.put(year, value);
        //添加年
        popYearSet.add(year);
      }

      popDataMap.put(country, yearlyData);
    }
  }

  //NOC转国家名
  void loadNocMapping() {
    Table table = loadTable("data/NOCs.csv", "header");
    for (TableRow row : table.rows()) {
      String noc = row.getString(0).trim();
      String countryName = row.getString(1).trim();
      nocToCountryMap.put(noc, countryName);
    }
  }

  //加载国家
  void loadCountryStats() {
    ctyDataMap = new HashMap<String, CountryData>();
    Table table = loadTable("data/country_stats_2023.csv", "header");

    for (TableRow row : table.rows()) {
      String ctyName = row.getString("country").trim();
      String ctyRegion = row.getString("region").trim();
      float ctyLandArea = row.getFloat("land_area");
      float ctyFertilityRate = row.getFloat("fertility_rate");
      float ctyMedianAge = row.getFloat("median_age");

      CountryData c = new CountryData(ctyName, ctyRegion, ctyLandArea, ctyFertilityRate, ctyMedianAge);
      ctyDataMap.put(ctyName, c);
    }
  }

  //加载奥运数据
  void loadOlympicData() {
    Table table = loadTable("data/olympic.csv", "header");

    for (TableRow row : table.rows()) {
      String olyID = row.getString("ID").trim();
      String olyName = row.getString("Name").trim();
      String olySex = row.getString("Sex").trim();
      int olyAge = parseIntSafe(row.getString("Age"));
      float olyHeight = parseFloatSafe(row.getString("Height"));
      float olyWeight = parseFloatSafe(row.getString("Weight"));
      String olyTeam = row.getString("Team").trim();
      //String olyNoc = row.getString("NOC").trim();
      String olyNoc = row.getString("NOC").trim();
      //String olyCountryName = nocToCountryMap.containsKey(olyNoc) ? nocToCountryMap.get(olyNoc) : row.getString("NOC").trim();
      String olyCountryName = nocToCountryMap.getOrDefault(olyNoc, olyTeam);
      String olyGames = row.getString("Games").trim();
      int olyYear = parseIntSafe(row.getString("Year"));
      String olySeason = row.getString("Season").trim();
      String olyCity = row.getString("City").trim();
      String olySport = row.getString("Sport").trim();
      String olyEvent = row.getString("Event").trim();
      String olyMedal = row.getString("Medal").trim();

      //添加Team国家名
      //olyTeamSet.add(olyTeam);
      //替换国家全称
      olyCountryNameSet.add(olyCountryName);
      //添加奥运年
      olyYearSet.add(olyYear);

      OlypicData o = new OlypicData(
        olyID, olyName, olySex, olyAge, olyHeight, olyWeight, olyTeam,
        olyNoc, olyCountryName, olyGames, olyYear, olySeason, olyCity, olySport, olyEvent, olyMedal
        );
      olyDataList.add(o);
    }
  }

  //安全解析
  int parseIntSafe(String s) {
    try {
      return int(s);
    }
    catch (Exception e) {
      //nnnnnoooooo data
      return -1;
    }
  }

  float parseFloatSafe(String s) {
    try {
      return float(s);
    }
    catch (Exception e) {
      //NA
      return -1;
    }
  }

  //获取人口数据国家名
  ArrayList<String> getCtyName() {
    return new ArrayList<String>(popDataMap.keySet());
  }

  //获取奥运数据国家名
  ArrayList<String> getOlyCtyName() {
    ArrayList<String> names = new ArrayList<String>(olyCountryNameSet);
    Collections.sort(names);
    return names;
  }

  //通过NOC查国家名
  String getCountryNameByNoc(String noc) {
    return nocToCountryMap.containsKey(noc) ? nocToCountryMap.get(noc) : "";
  }


  //查询人口按年
  int getPopulation(String country, int year) {
    if (popDataMap.containsKey(country) && popDataMap.get(country).containsKey(year)) {
      return popDataMap.get(country).get(year);
    }
    return -1;
  }
  //查询人口表的所有年
  ArrayList<Integer> getPopYear() {
    ArrayList<Integer> years = new ArrayList<Integer>(popYearSet);
    Collections.sort(years);
    return years;
  }
  //查询奥运表的所有年
  ArrayList<Integer> getOlyYear() {
    ArrayList<Integer> years = new ArrayList<Integer>(olyYearSet);
    Collections.sort(years);
    return years;
  }

  //查询国家数据
  CountryData getCountryData(String name) {
    return ctyDataMap.get(name);
  }
  //查询国家面积
  float getLandAreaByCountry(String country) {
    CountryData data = getCountryData(country);
    if (data != null) {
      return data.ctyLandArea;
    }
    return -1;
  }
  //查询国家生育率
  float getFertilityRateByCountry(String country) {
    CountryData data = getCountryData(country);
    if (data != null) {
      return data.ctyFertilityRate;
    }
    return -1;
  }

  //查询人口密度
  float getPopulationDensity(String country, int year) {
    int population = getPopulation(country, year);
    CountryData c = getCountryData(country);

    if (c != null && c.ctyLandArea > 0 && population > 0) {
      return population / c.ctyLandArea;
    }
    return -1;
  }

  //查询国家中位年龄
  float getMedianAgeByCountry(String country) {
    CountryData data = getCountryData(country);
    if (data != null) {
      return data.ctyMedianAge;
    }
    return -1;
  }

  //查询人口增长率
  float getPopulationGrowthRate(String country, int year) {
    int current = getPopulation(country, year);
    int previous = getPopulation(country, year - 1);

    if (current > 0 && previous > 0) {
      return (current - previous) / (float) previous * 100.0;
    }
    return 0;
  }

  //查询国家奖牌数按年按性别
  int countMedals(String country, int year, String medalType, String sexFilter) {
    int count = 0;

    for (OlypicData d : olyDataList) {
      if (!d.olyMedal.equals("NA") &&
        d.olyCountryName.equals(country) &&
        d.olyYear == year &&
        d.olyMedal.equalsIgnoreCase(medalType) &&
        (sexFilter.equals("All") || d.olySex.equals(sexFilter))) {
        count++;
      }
    }
    return count;
  }

  //获取奖牌信息
  ArrayList<MedalSummary> getCountryMedalSummaryByYear(int year) {
    HashMap<String, MedalSummary> countrySummaryMap = new HashMap<>();
    HashSet<String> countedMedals = new HashSet<>();

    for (OlypicData d : olyDataList) {
      if (d.olyYear != year || d.olyMedal.equals("NA")) continue;

      //去重
      String key = d.olyCountryName + "_" + d.olyGames + "_" + d.olySport + "_" + d.olyEvent + "_" + d.olyMedal;

      if (countedMedals.contains(key)) continue;

      countedMedals.add(key);

      MedalSummary m = countrySummaryMap.getOrDefault(d.olyCountryName, new MedalSummary(d.olyCountryName));
      m.addMedal(d.olySex, d.olyMedal);
      countrySummaryMap.put(d.olyCountryName, m);
    }

    ArrayList<MedalSummary> result = new ArrayList<>(countrySummaryMap.values());
    result.sort((a, b) -> b.getTotal() - a.getTotal());
    return result;
  }

  //查询队伍人数
  int getTeamMemberCount(String country, int year) {
    HashSet<String> athleteIDs = new HashSet<String>();

    for (OlypicData d : olyDataList) {
      if (d.olyCountryName.equals(country) && d.olyYear == year) {
        athleteIDs.add(d.olyID);
      }
    }

    return athleteIDs.size();
  }

  //查询奖牌信息
  int getMedPValue(String country, int year) {
    HashSet<String> countedMedals = new HashSet<>();
    int totalMedals = 0;

    for (OlypicData d : olyDataList) {
      if (!d.olyMedal.equals("NA") &&
        d.olyCountryName.equals(country) &&
        d.olyYear == year) {

        //去重
        String key = d.olyCountryName + "_" + d.olyGames + "_" + d.olySport + "_" + d.olyEvent + "_" + d.olyMedal;

        if (!countedMedals.contains(key)) {
          countedMedals.add(key);
          totalMedals++;
        }
      }
    }
    return totalMedals;
  }
}

class OlypicData {
  String olyID, olyName, olySex, olyTeam, olyNoc, olyCountryName,
    olyGames, olySeason, olyCity, olySport, olyEvent, olyMedal;
  int olyYear;
  int olyAge;
  float olyHeight;
  float olyWeight;

  OlypicData(String olyID, String olyName, String olySex, int olyAge, float olyHeight, float olyWeight, String olyTeam,
    String olyNoc, String olyCountryName, String olyGames, int olyYear, String olySeason, String olyCity, String olySport, String olyEvent, String olyMedal) {
    this.olyID = olyID;
    this.olyName = olyName;
    this.olySex = olySex;
    this.olyAge = olyAge;
    this.olyHeight = olyHeight;
    this.olyWeight = olyWeight;
    this.olyTeam = olyTeam;
    this.olyNoc = olyNoc;
    this.olyGames = olyGames;
    this.olyYear = olyYear;
    this.olySeason = olySeason;
    this.olyCity = olyCity;
    this.olySport = olySport;
    this.olyEvent = olyEvent;
    this.olyMedal = olyMedal;
    this.olyCountryName = olyCountryName;
  }
}

//国家数据
class CountryData {
  String ctyName, ctyRegion;
  float ctyLandArea;
  float ctyFertilityRate;
  float ctyMedianAge;
  CountryData(String ctyName, String ctyRegion, float ctyLandArea, float ctyFertilityRate, float ctyMedianAge) {
    this.ctyName = ctyName;
    this.ctyRegion = ctyRegion;
    this.ctyLandArea = ctyLandArea;
    this.ctyFertilityRate = ctyFertilityRate;
    this.ctyMedianAge = ctyMedianAge;
  }
}

class MedalSummary {
  String country;

  int goldMale = 0, goldFemale = 0;
  int silverMale = 0, silverFemale = 0;
  int bronzeMale = 0, bronzeFemale = 0;
  //男性奖牌
  int maleCount = 0;
  //女性奖牌
  int femaleCount = 0;

  MedalSummary(String country) {
    this.country = country;
  }

  void addMedal(String gender, String medal) {
    if (gender.equals("M")) {
      maleCount++;
      if (medal.equals("Gold")) goldMale++;
      else if (medal.equals("Silver")) silverMale++;
      else if (medal.equals("Bronze")) bronzeMale++;
    } else if (gender.equals("F")) {
      femaleCount++;
      if (medal.equals("Gold")) goldFemale++;
      else if (medal.equals("Silver")) silverFemale++;
      else if (medal.equals("Bronze")) bronzeFemale++;
    }
  }

  int getTotal() {
    return maleCount + femaleCount;
  }
}
