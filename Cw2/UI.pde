
// Display color legend
void displayLegend() {
  int legendWidth = 200;
  int legendHeight = 100;
  int legendX = width - legendWidth - 20;
  int legendY = height - legendHeight - 20;
  // Semi-transparent background
  fill(40, 45, 50, 200);
  stroke(60, 65, 70);
  strokeWeight(1);
  rect(legendX, legendY, legendWidth, legendHeight, 8);
  // Title
  fill(255);
  textAlign(CENTER, TOP);
  textSize(14);
  text("Population Growth", legendX + legendWidth/2, legendY + 10);
  // Draw gradient
  int gradientY = legendY + 40;
  int gradientHeight = 20;
  for (int i = 0; i < legendWidth/2; i++) {
    float blueIntensity = map(i, 0, legendWidth/2, 0.7, 1.0);
    stroke(0, 0, 255 * blueIntensity, 180);
    line(legendX + i, gradientY, legendX + i, gradientY + gradientHeight);
  }
  for (int i = 0; i < legendWidth/2; i++) {
    float redIntensity = map(i, 0, legendWidth/2, 0.7, 1.0);
    stroke(255 * redIntensity, 0, 0, 180);
    line(legendX + legendWidth/2 + i, gradientY, legendX + legendWidth/2 + i, gradientY + gradientHeight);
  }
  fill(255);
  textAlign(LEFT, CENTER);
  textSize(11);
  text("-20%", legendX + 5, gradientY + gradientHeight + 12);
  textAlign(CENTER, CENTER);
  text("0%", legendX + legendWidth/2, gradientY + gradientHeight + 12);
  textAlign(RIGHT, CENTER);
  text("+20%", legendX + legendWidth - 5, gradientY + gradientHeight + 12);
  textAlign(LEFT, BASELINE);
}

// Display search interface
void displaySearchInterface() {
  int searchX = 20;
  int searchY = menuSystem.headerHeight + 20;
  int searchWidth = 250;
  int searchHeight = 30;
  fill(40, 45, 50, 230);
  stroke(60, 65, 70);
  strokeWeight(2);
  rect(searchX, searchY, searchWidth, searchHeight, 8);
  fill(30, 35, 40);
  stroke(80, 90, 100);
  strokeWeight(1);
  rect(searchX + 10, searchY + 5, searchWidth - 70, searchHeight - 10, 4);
  textAlign(LEFT, CENTER);
  if (searchQuery.length() > 0) {
    fill(255);
    text(searchQuery, searchX + 15, searchY + searchHeight/2);
  } else {
    fill(150);
    text("Search cities...", searchX + 15, searchY + searchHeight/2);
  }
  boolean hoverSearch = mouseX >= searchX + searchWidth - 55 && mouseX <= searchX + searchWidth - 10 &&
                        mouseY >= searchY + 5 && mouseY <= searchY + searchHeight - 5;
  if (hoverSearch) fill(70, 130, 180);
  else fill(50, 80, 120);
  rect(searchX + searchWidth - 55, searchY + 5, 45, searchHeight - 10, 4);
  fill(255);
  textAlign(CENTER, CENTER);
  text("Search", searchX + searchWidth - 32, searchY + searchHeight/2);
  if (searchResults.size() > 0) {
    int resultsHeight = min(5, searchResults.size()) * 30 + 10;
    fill(40, 45, 50, 230);
    stroke(60, 65, 70);
    strokeWeight(1);
    rect(searchX, searchY + searchHeight + 5, searchWidth, resultsHeight, 8);
    textAlign(LEFT, CENTER);
    for (int i = 0; i < min(5, searchResults.size()); i++) {
      City city = searchResults.get(i);
      boolean hoverResult = mouseX >= searchX && mouseX <= searchX + searchWidth &&
                            mouseY >= searchY + searchHeight + 10 + i * 30 &&
                            mouseY <= searchY + searchHeight + 10 + (i+1) * 30;
      if (hoverResult) {
        fill(70, 130, 180, 150);
        noStroke();
        rect(searchX + 5, searchY + searchHeight + 10 + i * 30, searchWidth - 10, 25, 4);
      }
      fill(255);
      text(city.name, searchX + 15, searchY + searchHeight + 22 + i * 30);
    }
  }
  textAlign(LEFT, BASELINE);
}

// Display city info panel (hover/pin)
void displayHoverInfo(City city) {
  // Ensure UI is not affected by 3D lighting
  noLights();
  hint(DISABLE_DEPTH_TEST);
  
  float pop1991 = city.pop1991;
  float pop2001 = city.pop2001;
  float pop2011 = city.pop2011;
  float growth9101 = ((pop2001 - pop1991) / pop1991) * 100;
  float growth0111 = ((pop2011 - pop2001) / pop2001) * 100;
  int panelWidth = 320;
  int panelHeight = 240;
  int panelX, panelY;
  
  if (city == pinnedCity) {
    panelX = 20;
    panelY = height - panelHeight - 20;
  } else {
    panelX = width - panelWidth - 20;
    panelY = menuSystem.headerHeight + 10;
  }
  
  // Panel background
  fill(40, 45, 50, 250);
  stroke(60, 65, 70);
  strokeWeight(2);
  rect(panelX, panelY, panelWidth, panelHeight, 15);
  
  // Header background - much darker colors for better contrast
  if (city == pinnedCity) {
    fill(150, 110, 0); // Very dark golden yellow for pinned cities
  } else {
    fill(30, 80, 150); // Darker blue for hovered cities
  }
  noStroke();
  rect(panelX, panelY, panelWidth, 50, 15, 15, 0, 0);
  
  // City name - white text with darker background for readability
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(26);
  text(city.name, panelX + panelWidth/2, panelY + 25);
  
  // Data section
  textAlign(LEFT, TOP);
  textSize(20);
  fill(255);
  text("Population Data:", panelX + 20, panelY + 65);
  
  // Column headers
  textSize(18);
  fill(220);
  text("Census Year", panelX + 30, panelY + 95);
  text("Population", panelX + 140, panelY + 95);
  text("Growth", panelX + 240, panelY + 95);
  
  // Separator line
  stroke(80, 90, 100);
  strokeWeight(1);
  line(panelX + 20, panelY + 115, panelX + panelWidth - 20, panelY + 115);
  
  // Data rows - larger font
  noStroke();
  textSize(18);
  
  // 1991 row
  fill(255);
  text("1991", panelX + 30, panelY + 125);
  text(nfc((int)pop1991), panelX + 140, panelY + 125);
  fill(200);
  text("-", panelX + 240, panelY + 125);
  
  // 2001 row
  fill(255);
  text("2001", panelX + 30, panelY + 150);
  text(nfc((int)pop2001), panelX + 140, panelY + 150);
  if (growth9101 > 0) {
    fill(50, 220, 50); // Bright green for positive growth
  } else if (growth9101 < 0) {
    fill(255, 60, 60); // Bright red for negative growth
  } else {
    fill(200);
  }
  text(nf(growth9101, 0, 1) + "%", panelX + 240, panelY + 150);
  
  // 2011 row
  fill(255);
  text("2011", panelX + 30, panelY + 175);
  text(nfc((int)pop2011), panelX + 140, panelY + 175);
  if (growth0111 > 0) {
    fill(50, 220, 50); // Bright green for positive growth
  } else if (growth0111 < 0) {
    fill(255, 60, 60); // Bright red for negative growth
  } else {
    fill(200);
  }
  text(nf(growth0111, 0, 1) + "%", panelX + 240, panelY + 175);
  
  // Pin/Unpin button 
  int btnX = panelX + panelWidth/2 - 50;
  int btnY = panelY + panelHeight - 40;
  int btnW = 100;
  int btnH = 30;
  
  boolean hoverBtn = mouseX >= btnX && mouseX <= btnX + btnW && mouseY >= btnY && mouseY <= btnY + btnH;
  if (hoverBtn) {
    fill(160, 180, 200); // Lighter blue-gray for hover
    stroke(200, 220, 240);
  } else {
    fill(120, 140, 160); // Medium blue-gray for normal state
    stroke(160, 180, 200);
  }
  
  strokeWeight(2);
  rect(btnX, btnY, btnW, btnH, 8);
  
  // Button text - always white for good contrast
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(18);
  text(city == pinnedCity ? "Unpin" : "Pin", btnX + btnW/2, btnY + btnH/2);
  
  textAlign(LEFT, BASELINE);
  
  // Re-enable depth testing for next frame
  hint(ENABLE_DEPTH_TEST);
}
// Display filter indicator
void displayFilterIndicator() {
  int total = dataManager.cities.size();
  int visible = 0;
  for (City c : dataManager.cities) {
    float pop = (currentCensusYear==1991?c.pop1991:(currentCensusYear==2001?c.pop2001:c.pop2011));
    if (pop>=populationFilter) visible++;
  }
  fill(40,45,50,200);
  noStroke();
  rect(width/2-150, height-40,300,30,8);
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(14);
  text("Showing "+visible+" of "+total+" cities (pop > "+nfc((int)populationFilter)+")", width/2, height-25);
  textAlign(LEFT, BASELINE);
}

// Display help screen
void displayHelpScreen() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();
  fill(0,0,0,180);
  noStroke();
  rect(0,0,width,height);
  int w=500,h=620;
  int x=(width-w)/2, y=(height-h)/2;
  fill(40,45,50,240);
  stroke(60,65,70);
  strokeWeight(2); rect(x,y,w,h,15);
  fill(255); textAlign(CENTER,TOP);
  textSize(30); text("Controls Reference", x+w/2, y+25);
  textAlign(LEFT,TOP);
  textSize(20);
  int tx=x+40, ty=y+80, lh=24;
  println(); // placeholder
  // list controls...
  closeButtonX=x+w/2-50; closeButtonY=y+h-50; closeButtonWidth=100; closeButtonHeight=30;
  boolean ch=(mouseX>=closeButtonX&&mouseX<=closeButtonX+closeButtonWidth&&mouseY>=closeButtonY&&mouseY<=closeButtonY+closeButtonHeight);
  if(ch){fill(80,100,120);stroke(120,160,200);}else{fill(60,70,80);stroke(100,120,140);} strokeWeight(1);
  rect(closeButtonX,closeButtonY,closeButtonWidth,closeButtonHeight,5);
  fill(255); textAlign(CENTER,CENTER);
  text("Close (H)", closeButtonX+closeButtonWidth/2, closeButtonY+closeButtonHeight/2);
  hint(ENABLE_DEPTH_TEST);
  textAlign(LEFT, BASELINE);
}
