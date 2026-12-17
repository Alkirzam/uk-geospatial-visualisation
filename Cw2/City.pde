class City {
  String name;
  float x, y;
  float pop1991, pop2001, pop2011;
  boolean isHovered = false;
  boolean isPinned = false;
  boolean isFiltered = false; 
  color barColor;
  
  // Animation variables
  float currentHeight = 0;
  float targetHeight = 0;
  float animationSpeed = 0.1;
  
  City(String name, float x, float y, float pop1991, float pop2001, float pop2011) {
    this.name = name;
    this.x = x;
    this.y = y;
    this.pop1991 = pop1991;
    this.pop2001 = pop2001;
    this.pop2011 = pop2011;
    this.barColor = color(255, 0, 0, 150);
  }
  
  void display(int censusYear) {
    // Skip if filtered out
    if (isFiltered && !isPinned) return;
    
    float population = (censusYear == 1991) ? pop1991 : (censusYear == 2001) ? pop2001 : pop2011;
    
    // Calculate growth rate for color coding
    float prevPopulation = (censusYear == 1991) ? 0 : 
                           (censusYear == 2001) ? pop1991 : pop2001;
    
    float growthRate = 0;
    if (prevPopulation > 0) {
      growthRate = ((population - prevPopulation) / prevPopulation) * 100;
    }
    
    // Enhanced color scheme
    if (growthRate < 0) {
      float blueIntensity = map(constrain(growthRate, -20, 0), -20, 0, 0.5, 1.0);
      barColor = color(50, 100, 255 * blueIntensity, isHovered ? 220 : 180);
    } else {
      float redIntensity = map(constrain(growthRate, 0, 20), 0, 20, 0.5, 1.0);
      barColor = color(255 * redIntensity, 100 + (155 * (1-redIntensity)), 0, isHovered ? 220 : 180);
    }
    
    // Height scaling
    float scaleFactor = 0.001;
    float baseElevation = 2; // Small elevation from the map
    
    // Height calculation
    if (population > 0) {
      targetHeight = population * scaleFactor;
      targetHeight = min(targetHeight, 500);
      targetHeight = max(targetHeight, 10);
    } else {
      targetHeight = 0;
    }
    
    // Animate height changes
    animationSpeed = 0.2;
    if (abs(currentHeight - targetHeight) > 0.1) {
      currentHeight += (targetHeight - currentHeight) * animationSpeed;
    } else {
      currentHeight = targetHeight;
    }
    
    // Check if city is in view before detailed rendering
    float distanceToCamera = dist(-cam.offsetX, -cam.offsetY, 0, x, y, 0);
    boolean isNearby = distanceToCamera < 300 / cam.zoomFactor;
    
    // Skip detailed rendering for distant, small cities
    if (!isNearby && !isHovered && !isPinned && population < 100000) {
      pushMatrix();
      translate(x, y, 0);
      fill(barColor, 120);
      sphere(3);
      popMatrix();
      return;
    }
    
    pushMatrix();
      translate(x, y, 0);
      
      // Draw a marker at the city location
      if (isHovered || isPinned) {
        if (isPinned) {
          fill(255, 215, 0); 
          sphere(8);
        } else {
          fill(0, 100, 255);
          sphere(7);
        }
      } else {
        // Size marker proportionally to population
        float markerSize = map(constrain(population, 10000, 1000000), 10000, 1000000, 3, 6);
        fill(barColor);
        sphere(markerSize);
      }
      
      // Draw shadow beneath the bar
      pushMatrix();
      rotateX(HALF_PI);
      fill(0, 0, 0, 60);
      ellipse(0, 0, 16, 16);
      popMatrix();
      
      // Draw the 3D box for the city population
      pushMatrix();
      // Lift the bar slightly above the map
      translate(0, 0, baseElevation + currentHeight/2);
      
      // Apply the calculated color
      fill(barColor);
      
      // Make the bar slightly wider when hovered for better visibility
      if (isHovered || isPinned) {
        box(15, 15, currentHeight);
      } else {
        box(10, 10, currentHeight);
      }
      popMatrix();
      
      // Determine label visibility based on importance and proximity
      boolean showDetailedLabel = isHovered || isPinned;
      boolean showSimpleLabel = !showDetailedLabel && 
                               (population > 500000 || 
                               (isNearby && population > 100000));
      
      if (showDetailedLabel || showSimpleLabel) {
        // Define label position
        float labelOffset = baseElevation + currentHeight + 50;
        
        // Draw connecting line between the bar and label with bright, visible color
        float lineStartZ = baseElevation + currentHeight; // Start at the top of the bar
        float lineEndZ = labelOffset; // End at the label position
        
        // Use a bright gold color for pinned cities, white for hovered, bright colors for others
        if (isPinned) {
          stroke(255, 215, 0, 255); // Bright gold, fully opaque
        } else if (isHovered) {
          stroke(255, 255, 255, 255); // Bright white, fully opaque
        } else {
          // For regular cities with labels, use contrasting colors
          if (growthRate > 0) {
            stroke(255, 100, 100, 255); // Bright red for positive growth
          } else {
            stroke(100, 150, 255, 255); // Bright blue for negative growth
          }
        }
        strokeWeight(3); // Thicker line for better visibility
        
        // Draw the connecting line
        line(0, 0, lineStartZ, 0, 0, lineEndZ);
        
        // Position labels above the bar
        pushMatrix();
        translate(0, 0, labelOffset);
        
        // Counter-rotate the text to always face camera
        rotateZ(-mapRotateZ);
        rotateY(-mapRotateY);
        rotateX(-mapTilt);
        
        textAlign(CENTER, CENTER);
        
        if (showDetailedLabel) {
          // ===== IMPROVED DETAILED LABEL =====
          textSize(16);
          
          // City name panel
          float nameWidth = textWidth(name) + 30;
          float nameHeight = 30;
          
          // Background panel
          fill(40, 45, 50, 250);
          
          if (isPinned) {
            stroke(255, 215, 0);
          } else {
            stroke(0, 100, 255);
          }
          
          strokeWeight(1.5);
          rect(-nameWidth/2, -nameHeight/2, nameWidth, nameHeight, 8);
          
          // City name
          fill(255);
          text(name, 0, 0);
          
          // Population label - formatting depends on mode
          textSize(14);
          String popText;
          
          if (comparisonMode) {
            // In comparison mode, show both years
            if (censusYear == 2011 && comparisonYear == 1991) {
              popText = "1991: " + nfc((int)pop1991) + " | 2011: " + nfc((int)pop2011);
            } else if (censusYear == 2011 && comparisonYear == 2001) {
              popText = "2001: " + nfc((int)pop2001) + " | 2011: " + nfc((int)pop2011);
            } else {
              popText = nfc((int)population);
            }
          } else {
            // In standard mode, just show current year population
            popText = nfc((int)population);
          }
          
          float popWidth = textWidth(popText) + 30;
          float popHeight = 30;
          
          // Draw population panel
          fill(40, 45, 50, 250);
          rect(-popWidth/2, nameHeight/2 + 5, popWidth, popHeight, 8);
          
          fill(255);
          text(popText, 0, nameHeight/2 + 5 + popHeight/2);
          
          // Growth indicator with improved visibility
          if (growthRate != 0 && prevPopulation > 0) {
            textSize(14);
            
            String growthText;
            float growthValue;
            
            if (comparisonMode) {
              if (censusYear == 2011 && comparisonYear == 1991) {
                growthValue = ((pop2011 - pop1991) / pop1991) * 100;
                growthText = nf(growthValue, 0, 1) + "% change";
              } else if (censusYear == 2011 && comparisonYear == 2001) {
                growthValue = ((pop2011 - pop2001) / pop2001) * 100;
                growthText = nf(growthValue, 0, 1) + "% change";
              } else {
                growthValue = growthRate;
                growthText = nf(growthRate, 0, 1) + "% since " + (censusYear == 2001 ? "1991" : "2001");
              }
            } else {
              growthValue = growthRate;
              growthText = nf(growthRate, 0, 1) + "% since " + (censusYear == 2001 ? "1991" : "2001");
            }
            
            float growthWidth = textWidth(growthText) + 30;
            float growthHeight = 30;
            
            // Dark background for better readability
            fill(40, 45, 50, 250);
            rect(-growthWidth/2, nameHeight/2 + popHeight + 10, growthWidth, growthHeight, 8);
            
            // Use highly visible colors for growth text
            if (growthValue > 0) {
              fill(50, 255, 50); // Bright green
            } else {
              fill(255, 50, 50); // Bright red
            }
            
            text(growthText, 0, nameHeight/2 + popHeight + 10 + growthHeight/2);
          }
          
        } else {
          // Simplified label for important but not focused cities
          textSize(14);
          
          // Drop shadow
          fill(0, 100);
          text(name, 1, 1);
          
          // Background with good opacity
          fill(40, 45, 50, 220);
          stroke(150);
          strokeWeight(0.5);
          float labelWidth = textWidth(name) + 20;
          float labelHeight = 24;
          rect(-labelWidth/2, -labelHeight/2, labelWidth, labelHeight, 8);
          
          fill(255);
          text(name, 0, 0);
          
          // Add population as smaller text below for larger cities
          if (population > 500000) {
            textSize(12);
            String popText = nfc((int)population);
            float popWidth = textWidth(popText) + 20;
            
            fill(40, 45, 50, 220);
            rect(-popWidth/2, labelHeight/2 + 5, popWidth, 24, 8);
            
            fill(255);
            text(popText, 0, labelHeight/2 + 5 + 12);
          }
        }
        
        popMatrix();
      }
    popMatrix();
  }
  
  void displayComparison(int currentYear, int compareYear) {
    // For comparison mode 
    display(currentYear);
  }
  
  boolean isInView() {
    float margin = 200;
    float minX = -cam.offsetX - (width/2)/cam.zoomFactor - margin;
    float maxX = -cam.offsetX + (width/2)/cam.zoomFactor + margin;
    float minY = -cam.offsetY - (height/2)/cam.zoomFactor - margin;
    float maxY = -cam.offsetY + (height/2)/cam.zoomFactor + margin;
    return (x >= minX && x <= maxX && y >= minY && y <= maxY);
  }
  
  boolean checkHover(float mx, float my) {
    if (isFiltered && !isPinned) return false; // Don't allow hovering on filtered cities
    
    float distance = dist(x, y, mx, my);
    float population = (currentCensusYear == 1991) ? pop1991 : 
                       (currentCensusYear == 2001) ? pop2001 : pop2011;
    float baseRadius = 15;
    float popFactor = sqrt(population) * 0.0003;
    float zoomFactor = 1.0 / max(0.5, cam.zoomFactor);
    float hoverRadius = (baseRadius + popFactor) * zoomFactor;
    return distance < hoverRadius;
  }
  
  void togglePin() {
    isPinned = !isPinned;
    isFiltered = false; // Always ensure pinned cities aren't filtered
  }
}
