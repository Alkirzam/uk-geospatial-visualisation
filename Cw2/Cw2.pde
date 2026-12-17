// --- Global Variables ---
PImage ukMap;
DataManager dataManager;
CameraController cam;
int currentCensusYear = 2011;
int lastClickTime = 0;
int doubleClickThreshold = 250;
float populationFilter = 0;
float mapTilt = PI/12;
float mapRotateY = 0;
float mapRotateZ = 0;
City hoveredCity = null;
City pinnedCity = null;
boolean mouseDown = false;
boolean shiftPressed = false;
boolean controlPressed = false;
PVector lastMousePos = new PVector(0, 0);
int closeButtonX, closeButtonY, closeButtonWidth, closeButtonHeight;

// Comparison mode
boolean comparisonMode = false;
int comparisonYear = 1991;

// Menu variables
boolean showMenu = true;
boolean showHelp = false;
boolean showLegend = true;
MenuSystem menuSystem;

// Grid variables
boolean showGrid = true;

// Lighting
boolean enableLighting = true;
PVector lightPos = new PVector(0, -500, 500);

// Search
String searchQuery = "";
boolean searchActive = false;
ArrayList<City> searchResults = new ArrayList<City>();

void setup() {
  size(700, 800, P3D);
  ukMap = loadImage("uk_map.jpg");
  if (ukMap == null) {
    println("Error: uk_map.jpg not found in the data folder.");
  } else {
    println("Map loaded. " + ukMap.width + "x" + ukMap.height);
  }
  imageMode(CENTER);
  dataManager = new DataManager();
  dataManager.loadData("DataC.csv");
  cam = new CameraController();
  smooth();
  cam.offsetX = 0;
  cam.offsetY = 0;
  cam.zoomFactor = 1.0;
  menuSystem = new MenuSystem();
}

void draw() {
  background(20, 25, 30);
  if (!mouseDown) updateHoveredCity();
  int h = menuSystem.headerHeight;
  
  // Enable lighting for 3D elements
  if (enableLighting) {
    pushMatrix(); 
    lights(); 
    directionalLight(255,255,220,0,-0.5,-1); 
    directionalLight(100,100,150,0,1,-0.5); 
    popMatrix();
  }
  
  // 3D map content
  pushMatrix();
    translate(0, h);
    cam.apply();
    rotateX(mapTilt);
    rotateY(mapRotateY);
    rotateZ(mapRotateZ);
    if (showGrid) drawGrid();
    if (ukMap != null) {
      lights(); 
      noLights(); 
      image(ukMap, 0, 0);
      if (enableLighting) { 
        lights(); 
        directionalLight(255,255,220,0,-0.5,-1); 
        directionalLight(100,100,150,0,1,-0.5); 
      }
    }
    if (comparisonMode) dataManager.displayCitiesComparison(currentCensusYear, comparisonYear);
    else dataManager.displayCities(currentCensusYear);
  popMatrix();
  
  // Disable lighting and reset camera for 2D UI elements
  noLights();  
  camera();    // Reset camera to 2D view
  hint(DISABLE_DEPTH_TEST); // Ensure UI elements aren't affected by 3D depth
  
  // Draw all UI elements in 2D
  if (showMenu) menuSystem.display();
  if (showLegend) displayLegend();
  if (hoveredCity != null) displayHoverInfo(hoveredCity);
  if (pinnedCity != null && pinnedCity != hoveredCity) displayHoverInfo(pinnedCity);
  if (searchActive) displaySearchInterface();
  if (showHelp) displayHelpScreen();
  displayFilterIndicator();
  
  hint(ENABLE_DEPTH_TEST); // Re-enable depth testing for the next frame
}
// Hover detection
void updateHoveredCity() {
  if (hoveredCity != null && hoveredCity != pinnedCity) { hoveredCity.isHovered = false; hoveredCity = null; }
  if (mouseY < menuSystem.headerHeight || mouseX < 0 || mouseX > width || mouseY > height) return;
  float closest = 50; City closestCity = null;
  pushMatrix(); translate(0, menuSystem.headerHeight); cam.apply(); rotateX(mapTilt); rotateY(mapRotateY); rotateZ(mapRotateZ);
  for (City city : dataManager.cities) {
    float pop = (currentCensusYear==1991?city.pop1991:(currentCensusYear==2001?city.pop2001:city.pop2011));
    if (pop < populationFilter) continue;
    if (city == pinnedCity) { city.isPinned = true; continue; }
    float[] sp = new float[3]; screenXYZ(city.x, city.y, 0, sp);
    if (sp[2] < 0) continue;
    float d = dist(mouseX, mouseY, sp[0], sp[1]);
    float sz = 10 + sqrt(pop)*0.005;
    float r = max(10, sz * cam.zoomFactor * 0.2);
    if (d < r && d < closest) { closest = d; closestCity = city; }
  }
  popMatrix();
  if (closestCity != null) { closestCity.isHovered = true; hoveredCity = closestCity; }
}

// Grid
void drawGrid() {
  stroke(255,255,255,40); strokeWeight(0.5);
  float gs = 50;
  int hw = ceil(ukMap.width/2.0/gs)+1;
  int hh = ceil(ukMap.height/2.0/gs)+1;
  for (int i=-hh; i<=hh; i++) line(-ukMap.width/2, i*gs, ukMap.width/2, i*gs);
  for (int i=-hw; i<=hw; i++) line(i*gs, -ukMap.height/2, i*gs, ukMap.height/2);
}

// World to screen
void screenXYZ(float x, float y, float z, float[] res) {
  PMatrix3D mv = ((PGraphics3D)g).modelview.get();
  PMatrix3D pr = ((PGraphics3D)g).projection.get();
  float[] eye = new float[4], clip = new float[4], world = {x,y,z,1};
  mv.mult(world, eye); pr.mult(eye, clip);
  if (clip[3]!=0) { clip[0]/=clip[3]; clip[1]/=clip[3]; clip[2]/=clip[3]; }
  res[0] = (clip[0]+1)*width*0.5;
  res[1] = (1-clip[1])*height*0.5;
  res[2] = clip[2];
}

// Event handlers
void mousePressed() {
  // Check for double-click FIRST 
  int clickTime = millis();
  if (clickTime - lastClickTime < doubleClickThreshold) {
    // Double-click detected: snap to hovered city
    if (hoveredCity != null) {
      // Center camera on the city
      cam.offsetX = -hoveredCity.x;
      cam.offsetY = -hoveredCity.y;
      
      // Zoom in for better view
      cam.zoomFactor = 0.9; //  zoom level
      
      // Set a nice viewing angle
      mapTilt = PI/6; // Nice tilt angle for 3D effect
      mapRotateY = 0; // Reset rotation
      mapRotateZ = 0; // Reset spin
      
      // Pin the city that was double-clicked
      if (pinnedCity != null) {
        pinnedCity.isPinned = false;
      }
      pinnedCity = hoveredCity;
      hoveredCity.isPinned = true;
      
      // Filter to show only this city
      float cityPopulation = (currentCensusYear == 1991 ? hoveredCity.pop1991 : 
                             (currentCensusYear == 2001 ? hoveredCity.pop2001 : hoveredCity.pop2011));
      
      // Set filter to just below this city's population
      populationFilter = cityPopulation - 1;
      
      // Update the filter display
      if (menuSystem.updateFilterValue != null) {
        menuSystem.updateFilterValue.accept(populationFilter);
      }
      
      println("Snapped to: " + hoveredCity.name);
      lastClickTime = 0; // Reset to prevent triple click issues
      return; // Exit after snapping
    }
  }
  lastClickTime = clickTime;
  
  // Handle menu interactions first
  if (menuSystem.handleMousePressed()) {
    return;
  }
  
  // Handle search interface clicks
  if (searchActive && mouseY >= menuSystem.headerHeight + 20 && mouseY <= menuSystem.headerHeight + 50) {
    int searchX = 20;
    int searchWidth = 250;
    if (mouseX >= searchX + searchWidth - 55 && mouseX <= searchX + searchWidth - 10) {
      performSearch();
      return;
    }
  }
  
  // Handle search results clicks - UPDATED SECTION
  if (searchActive && searchResults.size() > 0) {
    int searchX = 20;
    int searchY = menuSystem.headerHeight + 20;
    int searchWidth = 250;
    int searchHeight = 30;
    
    for (int i = 0; i < min(5, searchResults.size()); i++) {
      if (mouseX >= searchX && mouseX <= searchX + searchWidth &&
          mouseY >= searchY + searchHeight + 10 + i * 30 &&
          mouseY <= searchY + searchHeight + 10 + (i+1) * 30) {
        City city = searchResults.get(i);
        
        // Clear previous pin if exists
        if (pinnedCity != null) {
          pinnedCity.isPinned = false;
          pinnedCity = null;
        }
        
        // Pin the selected city
        pinnedCity = city;
        city.isPinned = true;
        
        // Get the current population for the selected city
        float cityPopulation = (currentCensusYear == 1991 ? city.pop1991 : 
                               (currentCensusYear == 2001 ? city.pop2001 : city.pop2011));
        
        // Set the filter to just below the city's population
        populationFilter = cityPopulation - 1;
        
        // Update the filter display
        if (menuSystem.updateFilterValue != null) {
          menuSystem.updateFilterValue.accept(populationFilter);
        }
        
        searchActive = false;
        searchQuery = "";
        searchResults.clear();
        return;
      }
    }
  }
  
  // Handle pin/unpin button in hover info
  if (hoveredCity != null || pinnedCity != null) {
    City city = (pinnedCity != null && pinnedCity != hoveredCity) ? pinnedCity : hoveredCity;
    int panelWidth = 280;
    int panelHeight = 190;
    int panelX, panelY;
    
    if (city == pinnedCity) {
      panelX = 20;
      panelY = height - panelHeight - 20;
    } else {
      panelX = width - panelWidth - 20;
      panelY = menuSystem.headerHeight + 10;
    }
    
    int btnX = panelX + panelWidth/2 - 40;
    int btnY = panelY + panelHeight - 35;
    int btnW = 80;
    int btnH = 25;
    
    if (mouseX >= btnX && mouseX <= btnX + btnW && mouseY >= btnY && mouseY <= btnY + btnH) {
      if (city == pinnedCity) {
        city.isPinned = false;
        pinnedCity = null;
        // Reset filter when unpinning
        populationFilter = 0;
        if (menuSystem.updateFilterValue != null) {
          menuSystem.updateFilterValue.accept(populationFilter);
        }
      } else {
        if (pinnedCity != null) {
          pinnedCity.isPinned = false;
        }
        city.isPinned = true;
        pinnedCity = city;
      }
      return;
    }
  }
  
  // Handle help screen close button
  if (showHelp && mouseX >= closeButtonX && mouseX <= closeButtonX + closeButtonWidth &&
      mouseY >= closeButtonY && mouseY <= closeButtonY + closeButtonHeight) {
    showHelp = false;
    return;
  }
  
  // Store initial mouse position for dragging
  mouseDown = true;
  lastMousePos.set(mouseX, mouseY);
}
void mouseDragged() {
  // Handle menu interactions first
  if (menuSystem.handleMouseDragged()) {
    return;
  }
  
  if (!mouseDown) return;
  
  float dx = mouseX - lastMousePos.x;
  float dy = mouseY - lastMousePos.y;
  
  if (shiftPressed) {
    // Rotate map when shift is pressed
    mapRotateY += dx * 0.005;
    mapTilt += dy * 0.005;
    mapTilt = constrain(mapTilt, 0, PI/2);
  } else if (controlPressed) {
    // Spin map when control is pressed
    mapRotateZ += dx * 0.005;
  } else {
    // Pan map - using your CameraController's pan method
    cam.pan(dx, dy);
  }
  
  lastMousePos.set(mouseX, mouseY);
}

void mouseReleased() {
  mouseDown = false;
  menuSystem.handleMouseReleased();
}

void keyPressed() {
  if (key == CODED) {
    if (keyCode == SHIFT) shiftPressed = true;
    if (keyCode == CONTROL) controlPressed = true;
  }
  
  // Handle search input
  if (searchActive) {
    if (key == ENTER) {
      performSearch();
    } else if (key == BACKSPACE && searchQuery.length() > 0) {
      searchQuery = searchQuery.substring(0, searchQuery.length() - 1);
    } else if (key == ESC) {
      searchActive = false;
      searchQuery = "";
      searchResults.clear();
    } else if (key != CODED && searchQuery.length() < 30) {
      searchQuery += key;
    }
    return;
  }
  
  // Global keyboard shortcuts
  switch(key) {
    case 'h':
    case 'H':
      showHelp = !showHelp;
      break;
    case 's':
    case 'S':
      searchActive = !searchActive;
      if (!searchActive) {
        searchQuery = "";
        searchResults.clear();
      }
      break;
    case 'g':
    case 'G':
      showGrid = !showGrid;
      break;
    case 'e':
    case 'E':
      saveFrame("uk-population-map-####.png");
      println("Exported image");
      break;
    case 'r':
    case 'R':
      resetView();
      break;
    case '[':
      mapTilt = max(0, mapTilt - PI/36);
      break;
    case ']':
      mapTilt = min(PI/2, mapTilt + PI/36);
      break;
    case '9':
      mapRotateY -= PI/36;
      break;
    case '0':
      mapRotateY += PI/36;
      break;
    case '7':
      mapRotateZ -= PI/36;
      break;
    case '8':
      mapRotateZ += PI/36;
      break;
  }
}

void keyReleased() {
  if (key == CODED) {
    if (keyCode == SHIFT) shiftPressed = false;
    if (keyCode == CONTROL) controlPressed = false;
  }
}

void mouseWheel(MouseEvent event) {
  float e = event.getCount();
  // Use your CameraController's zoom method
  cam.zoom(e > 0 ? 0.9 : 1.1);
}

void resetView() {
  cam.offsetX = 0; cam.offsetY = 0; cam.zoomFactor = 1.0;
  mapTilt = PI/12; mapRotateY = 0; mapRotateZ = 0;
  if (pinnedCity != null) { pinnedCity.isPinned = false; pinnedCity = null; }
  // Reset filter too
  populationFilter = 0;
  if (menuSystem.updateFilterValue != null) {
    menuSystem.updateFilterValue.accept(populationFilter);
  }
  println("View reset to default");
}

// Helper function for search
void performSearch() {
  searchResults.clear();
  if (searchQuery.length() < 2) return;
  
  String query = searchQuery.toLowerCase();
  for (City city : dataManager.cities) {
    if (city.name.toLowerCase().contains(query)) {
      searchResults.add(city);
      if (searchResults.size() >= 5) break;
    }
  }
}
