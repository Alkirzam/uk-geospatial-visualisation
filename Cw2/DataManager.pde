class DataManager {
  ArrayList<City> cities;
  
  DataManager() {
    cities = new ArrayList<City>();
  }
  
  void loadData(String filename) {
    Table table = loadTable(filename, "header");
    if (table == null) {
      println("Error: " + filename + " not found.");
      return;
    }
    
    println("Found CSV file. Column titles: ");
    for (String col : table.getColumnTitles()) {
      println("  - " + col);
    }
    
    // Check which column format is used
    boolean hasNinetyOneColumn = false;
    for (String colName : table.getColumnTitles()) {
      if (colName.equals("1991")) {
        hasNinetyOneColumn = true;
        break;
      }
    }
    
    println("Using column format: " + (hasNinetyOneColumn ? "1991,2001,2011" : "Population1991,Population2001,Population2011"));
    
    for (TableRow row : table.rows()) {
      String name = row.getString("City");
      float x = row.getFloat("X");
      float y = row.getFloat("Y");
      
      // Handle different possible column names for population data
      float pop1991, pop2001, pop2011;
      
      // Based on the column format check
      if (hasNinetyOneColumn) {
        String s1991 = row.getString("1991");
        String s2001 = row.getString("2001");
        String s2011 = row.getString("2011");
        pop1991 = (s1991 != null && !s1991.equals("...")) ? parseFloat(s1991.replace(",", "")) : 0;
        pop2001 = (s2001 != null && !s2001.equals("...")) ? parseFloat(s2001.replace(",", "")) : 0;
        pop2011 = (s2011 != null && !s2011.equals("...")) ? parseFloat(s2011.replace(",", "")) : 0;
      } else {
        // Assume column names are Population1991, Population2001, Population2011
        pop1991 = row.getFloat("Population1991");
        pop2001 = row.getFloat("Population2001");
        pop2011 = row.getFloat("Population2011");
      }
      
      // Add the city
      cities.add(new City(name, x, y, pop1991, pop2001, pop2011));
    }
    
    println("Loaded " + cities.size() + " cities.");
  }
  
  // Standard display method
  void displayCities(int year) {
    for (City city : cities) {
      float population;
      if (year == 1991) population = city.pop1991;
      else if (year == 2001) population = city.pop2001;
      else population = city.pop2011;
      
      // Only display the pinned city if one is selected
      if (pinnedCity != null) {
        if (city == pinnedCity) {
          city.display(year);
        }
      } else {
        // Otherwise, show all cities above the population filter
        if (population >= populationFilter) {
          city.display(year);
        }
      }
    }
  }
  
  // Comparison mode display method 
  void displayCitiesComparison(int currentYear, int comparisonYear) {
    // If a city is pinned, display ONLY that city
    if (pinnedCity != null) {
      displayComparisonBars(pinnedCity, currentYear, comparisonYear);
      return; // Exit the method early - don't show other cities
    }
    
    // If no city is pinned, show all cities above the population filter
    // First display all non-hovered cities
    for (City c : cities) {
      float pop = (currentYear == 1991) ? c.pop1991 : (currentYear == 2001) ? c.pop2001 : c.pop2011;
      if (pop >= populationFilter && !c.isHovered && !c.isPinned) {
        displayComparisonBars(c, currentYear, comparisonYear);
      }
    }
    
    // Then display pinned cities (to ensure they appear on top)
    for (City c : cities) {
      float pop = (currentYear == 1991) ? c.pop1991 : (currentYear == 2001) ? c.pop2001 : c.pop2011;
      if ((pop >= populationFilter || c.isPinned) && c.isPinned) {
        displayComparisonBars(c, currentYear, comparisonYear);
      }
    }
    
    // Finally display hovered cities (to ensure they appear on top of everything)
    for (City c : cities) {
      float pop = (currentYear == 1991) ? c.pop1991 : (currentYear == 2001) ? c.pop2001 : c.pop2011;
      if ((pop >= populationFilter || c.isHovered) && c.isHovered && !c.isPinned) {
        displayComparisonBars(c, currentYear, comparisonYear);
      }
    }
  }
  
  // Helper method to display side-by-side comparison bars
  void displayComparisonBars(City city, int currentYear, int comparisonYear) {
    float currentPop = (currentYear == 1991) ? city.pop1991 : (currentYear == 2001) ? city.pop2001 : city.pop2011;
    float comparisonPop = (comparisonYear == 1991) ? city.pop1991 : (comparisonYear == 2001) ? city.pop2001 : city.pop2011;
    
    boolean isHighlighted = city.isHovered || city.isPinned;
    float baseElevation = 2; // Small elevation from the map
    
    pushMatrix();
      // Use the city's coordinates
      translate(city.x, city.y, 0);
      
      // Draw a marker at the city location - larger for easier hovering
      if (isHighlighted) {
        if (city.isPinned) {
          // Gold color for pinned cities
          fill(255, 215, 0); 
          sphere(8);       // Slightly larger for pinned
        } else {
          fill(0, 0, 255); // Blue when hovered
          sphere(7);       // Larger when hovered
        }
      } else {
        fill(255, 0, 0);
        sphere(5);       // Larger base size for easier hovering
      }
      
      // Draw shadow beneath the bars (subtle oval)
      pushMatrix();
      rotateX(HALF_PI); // Rotate to lie flat on map
      fill(0, 0, 0, 60);
      ellipse(0, 0, 20, 20);
      popMatrix();
      
      // Calculate bar heights
      float scaleFactor = 0.00005;
      float currentHeight = currentPop * scaleFactor;
      float comparisonHeight = comparisonPop * scaleFactor;
      
      // Draw the comparison bar (left side, older data)
      pushMatrix();
      translate(-8, 0, baseElevation + comparisonHeight/2); // Position to the left and lift
      
      // Color based on which year is being compared
      if (comparisonYear == 1991) {
        fill(100, 100, 200, isHighlighted ? 220 : 180); // Blue for 1991
      } else {
        fill(100, 200, 100, isHighlighted ? 220 : 180); // Green for 2001
      }
      
      // Make the bar slightly wider when hovered for better visibility
      if (isHighlighted) {
        box(8, 14, comparisonHeight);
      } else {
        box(6, 10, comparisonHeight);
      }
      popMatrix();
      
      // Draw the current year bar (right side)
      pushMatrix();
      translate(8, 0, baseElevation + currentHeight/2); // Position to the right and lift
      
      // Using current year color (red)
      fill(200, 100, 100, isHighlighted ? 220 : 180);
      
      // Make the bar slightly wider when hovered for better visibility
      if (isHighlighted) {
        box(8, 14, currentHeight);
      } else {
        box(6, 10, currentHeight);
      }
      popMatrix();
      
      // Only show labels for hovered/pinned cities or major cities
      boolean showLabel = isHighlighted || currentPop > 5000;
      
      if (showLabel) {
        // Increased label offset for better visibility
        float labelOffset = baseElevation + max(currentHeight, comparisonHeight) + 80; 
        pushMatrix();
        translate(0, 0, labelOffset);
        
        // Counter-rotate the text to always face camera
        rotateZ(-mapRotateZ);
        rotateY(-mapRotateY);
        rotateX(-mapTilt);
        
        // Draw label with improved background for better visibility
        textAlign(CENTER, CENTER);
        
        // City name label
        textSize(14);
        fill(40, 45, 50, 230);
        
        // Gold stroke for pinned cities, blue for hovered
        if (city.isPinned) {
          stroke(255, 215, 0);
        } else if (city.isHovered) {
          stroke(0, 100, 255);
        } else {
          stroke(150);
        }
        
        strokeWeight(1.5);
        float nameWidth = textWidth(city.name) + 20;
        float nameHeight = 24;
        rect(-nameWidth/2, -nameHeight/2, nameWidth, nameHeight, 5);
        
        // City name
        fill(255);
        text(city.name, 0, 0);
        
        if (isHighlighted) {
          // Population comparison - show both values and growth
          textSize(11);
          String currentYearStr = String.valueOf(currentYear);
          String comparisonYearStr = String.valueOf(comparisonYear);
          
          String popInfo = comparisonYearStr + ": " + nfc((int)comparisonPop) + 
                           " | " + currentYearStr + ": " + nfc((int)currentPop);
          
          // Calculate growth 
          float growthPct = ((currentPop - comparisonPop) / comparisonPop) * 100;
          String growthText = nf(growthPct, 0, 1) + "% change";
          
          // Show background for population info
          fill(40, 45, 50, 230);
          stroke(150);
          strokeWeight(1);
          float popWidth = textWidth(popInfo) + 20;
          float popHeight = 20;
          rect(-popWidth/2, nameHeight/2 + 5, popWidth, popHeight, 5);
          
          // Population text
          fill(255);
          text(popInfo, 0, nameHeight/2 + 5 + popHeight/2);
          
          // ===== Growth info with background ======
          // Create a panel for the growth text with color based on growth direction
          float growthY = nameHeight/2 + popHeight + 5;
          
          // Background color based on growth direction
          if (growthPct > 0) {
            fill(40, 100, 40, 230); // Dark green background for positive growth
          } else if (growthPct < 0) {
            fill(100, 40, 40, 230); // Dark red background for negative growth
          } else {
            fill(60, 60, 60, 230); // Dark gray for zero growth
          }
          
          stroke(150);
          strokeWeight(1);
          float growthWidth = textWidth(growthText) + 20;
          float growthHeight = 20;
          rect(-growthWidth/2, growthY, growthWidth, growthHeight, 5);
          
          // Text color based on growth direction
          if (growthPct > 0) {
            fill(100, 255, 100); // Bright green for positive
          } else if (growthPct < 0) {
            fill(255, 100, 100); // Bright red for negative
          } else {
            fill(220, 220, 220); // Light gray for zero
          }
          
          text(growthText, 0, growthY + growthHeight/2);
          // ===== END OF SECTION =====
        }
        
        popMatrix();
      }
    popMatrix();
  }
  
  // Finds the city with the highest population in the current census year
  City getMaxPopulationCity(int censusYear) {
    City maxCity = null;
    float maxPop = 0;
    
    for (City c : cities) {
      float pop = (censusYear == 1991) ? c.pop1991 : 
                 (censusYear == 2001) ? c.pop2001 : c.pop2011;
      
      if (pop > maxPop) {
        maxPop = pop;
        maxCity = c;
      }
    }
    
    return maxCity;
  }
  
  // Returns all cities sorted by population for the current census year
  ArrayList<City> getCitiesByPopulation(int censusYear, boolean descending) {
    ArrayList<City> sortedCities = new ArrayList<City>(cities);
    
    // Sort cities by population
    java.util.Collections.sort(sortedCities, new java.util.Comparator<City>() {
      public int compare(City a, City b) {
        float popA = (censusYear == 1991) ? a.pop1991 : 
                    (censusYear == 2001) ? a.pop2001 : a.pop2011;
        float popB = (censusYear == 1991) ? b.pop1991 : 
                    (censusYear == 2001) ? b.pop2001 : b.pop2011;
        
        if (descending) {
          return Float.compare(popB, popA); // Descending order
        } else {
          return Float.compare(popA, popB); // Ascending order
        }
      }
    });
    
    return sortedCities;
  }
  
  // Returns all cities sorted by growth rate
  ArrayList<City> getCitiesByGrowthRate(int fromYear, int toYear, boolean descending) {
    ArrayList<City> sortedCities = new ArrayList<City>(cities);
    
    // Sort cities by growth rate
    java.util.Collections.sort(sortedCities, new java.util.Comparator<City>() {
      public int compare(City a, City b) {
        float startPopA = (fromYear == 1991) ? a.pop1991 : a.pop2001;
        float endPopA = (toYear == 2001) ? a.pop2001 : a.pop2011;
        float startPopB = (fromYear == 1991) ? b.pop1991 : b.pop2001;
        float endPopB = (toYear == 2001) ? b.pop2001 : b.pop2011;
        
        // Calculate growth rates
        float growthA = 0;
        float growthB = 0;
        
        if (startPopA > 0) growthA = ((endPopA - startPopA) / startPopA) * 100;
        if (startPopB > 0) growthB = ((endPopB - startPopB) / startPopB) * 100;
        
        if (descending) {
          return Float.compare(growthB, growthA); // Descending order
        } else {
          return Float.compare(growthA, growthB); // Ascending order
        }
      }
    });
    
    return sortedCities;
  }
}
