
// MenuSystem class and related UI controls
class MenuSystem {
  int headerHeight = 120; 
  int menuPadding = 5;
  ArrayList<DropdownMenu> dropdowns;
  ArrayList<MenuButton> buttons;
  String yearLabel = "2011";
  DropdownMenu activeDropdown = null;
  Consumer<Float> updateFilterValue;

  MenuSystem() {
    dropdowns = new ArrayList<DropdownMenu>();
    buttons = new ArrayList<MenuButton>();
    setupDropdowns();
  }

  void updateYearLabel(String year) {
    yearLabel = year;
    for (DropdownMenu d : dropdowns) {
      if (d.id.equals("census")) d.label = "Census Year: " + year;
    }
  }

  void setupDropdowns() {
    int buttonWidth = 220; 
    int buttonHeight = 70; 
    int spacing = 20;

    // Census Year Dropdown
    DropdownMenu census = new DropdownMenu("Census Year: " + yearLabel, 20, 20, buttonWidth, buttonHeight);
    census.id = "census";
    census.addItem("1991 Census", () -> { currentCensusYear=1991; yearLabel="1991"; census.label="Census Year: 1991"; });
    census.addItem("2001 Census", () -> { currentCensusYear=2001; yearLabel="2001"; census.label="Census Year: 2001"; });
    census.addItem("2011 Census", () -> { currentCensusYear=2011; yearLabel="2011"; census.label="Census Year: 2011"; });
    dropdowns.add(census);

    // View Controls
    DropdownMenu view = new DropdownMenu("View Controls", 20+buttonWidth+spacing, 20, buttonWidth, buttonHeight);
    view.id = "view";
    view.addItem("Reset View", () -> resetView());
    view.addItem("Tilt Down [", () -> { mapTilt=max(0,mapTilt-PI/36); });
    view.addItem("Tilt Up ]", () -> { mapTilt=min(PI/2,mapTilt+PI/36); });
    view.addItem("Rotate Left 9", () -> { mapRotateY-=PI/36; });
    view.addItem("Rotate Right 0", () -> { mapRotateY+=PI/36; });
    view.addItem("Spin Left 7", () -> { mapRotateZ-=PI/36; });
    view.addItem("Spin Right 8", () -> { mapRotateZ+=PI/36; });
    dropdowns.add(view);

    // Filter Controls
    DropdownMenu filter = new DropdownMenu("Population Filter", 20+2*(buttonWidth+spacing), 20, buttonWidth, buttonHeight);
    filter.id = "filter";
    filter.hasSlider = true;
    updateFilterValue = (v) -> {
      populationFilter=v;
      filter.label = "Filter: " + nfc((int)populationFilter);
    };
    filter.slider = new MenuSlider("Population Filter", filter.x+15, filter.y+buttonHeight+25,
                                  buttonWidth-20,30,0,500000,populationFilter,updateFilterValue); // Increased slider height
    dropdowns.add(filter);

    // View Mode
    DropdownMenu mode = new DropdownMenu("View Mode",20+3*(buttonWidth+spacing),20,buttonWidth,buttonHeight);
    mode.id = "mode";
    mode.addItem("Standard View", ()->{ comparisonMode=false; mode.label="View Mode: Standard"; });
    mode.addItem("Compare with 1991", ()->{ comparisonMode=true; comparisonYear=1991; mode.label="View Mode: Compare '91"; });
    mode.addItem("Compare with 2001", ()->{ comparisonMode=true; comparisonYear=2001; mode.label="View Mode: Compare '01"; });
    dropdowns.add(mode);

    // Second row buttons
    int y2 = 20+buttonHeight+10;
    int sbw=110; 
    int sbh=40; 
    buttons.add(new MenuButton("Help (H)",20,y2,sbw,sbh,()->{ showHelp=!showHelp; }));
    buttons.add(new MenuButton("Search (S)",20+sbw+10,y2,sbw,sbh,()->{ searchActive=!searchActive; if(!searchActive){ searchQuery=""; searchResults.clear(); }}));
    buttons.add(new MenuButton("Grid (G)",20+2*(sbw+10),y2,sbw,sbh,()->{ showGrid=!showGrid; }));
    buttons.add(new MenuButton("Export (E)",20+3*(sbw+10),y2,sbw,sbh,()->{ saveFrame("uk-population-map-####.png"); println("Exported image"); }));
    buttons.add(new MenuButton("Top 10 Cities",20+4*(sbw+10),y2,sbw+40,sbh,()->{
      ArrayList<City> sorted=new ArrayList<>(dataManager.cities);
      sorted.sort((a,b)->{ float pa=(currentCensusYear==1991?a.pop1991:(currentCensusYear==2001?a.pop2001:a.pop2011));
                         float pb=(currentCensusYear==1991?b.pop1991:(currentCensusYear==2001?b.pop2001:b.pop2011));
                         return Float.compare(pb,pa);
      });
      if(sorted.size()>=10){ City t=sorted.get(9);
        populationFilter=(currentCensusYear==1991?t.pop1991:(currentCensusYear==2001?t.pop2001:t.pop2011))-1;
        updateFilterValue.accept(populationFilter);
      }
    }));
  }

  void display() {
    fill(40,45,50); noStroke(); rect(0,0,width,headerHeight);
    fill(255); textAlign(RIGHT,CENTER); 
    textSize(40); 
    text("UK Population Map", width-30, headerHeight/2-20);
    textSize(22); 
    text("Census Data Visualization",width-30,headerHeight/2+15);
    for(DropdownMenu d:dropdowns) d.display();
    for(MenuButton b:buttons) b.display();
    textAlign(LEFT,BASELINE);
  }

  boolean handleMousePressed() {
    for (MenuButton b:buttons) if(b.checkClick()) return true;
    for (DropdownMenu d:dropdowns) {
      if (d.checkHeaderClick()) {
        if(activeDropdown!=null&&activeDropdown!=d) activeDropdown.isOpen=false;
        activeDropdown=d.isOpen?d:null;
        return true;
      }
    }
    if(activeDropdown!=null) {
      if(activeDropdown.checkItemsClick()){ activeDropdown.isOpen=false; activeDropdown=null; return true; }
      if(activeDropdown.hasSlider && activeDropdown.slider.checkClick()) return true;
    }
    if(activeDropdown!=null){ activeDropdown.isOpen=false; activeDropdown=null; }
    return false;
  }

  boolean handleMouseDragged() {
    if(activeDropdown!=null && activeDropdown.hasSlider && activeDropdown.slider.isDragging) {
      float nx=constrain(mouseX, activeDropdown.slider.x, activeDropdown.slider.x+activeDropdown.slider.w);
      activeDropdown.slider.currentVal=map(nx,activeDropdown.slider.x,activeDropdown.slider.x+activeDropdown.slider.w,
                                           activeDropdown.slider.minVal,activeDropdown.slider.maxVal);
      activeDropdown.slider.action.accept(activeDropdown.slider.currentVal);
      return true;
    }
    return false;
  }

  void handleMouseReleased() {
    if(activeDropdown!=null && activeDropdown.hasSlider) activeDropdown.slider.isDragging=false;
  }
}

// DropdownMenu class
class DropdownMenu {
  int x,y,w,h;
  String label;
  String id;
  boolean isOpen=false;
  boolean hasSlider=false;
  MenuSlider slider;
  ArrayList<DropdownItem> items;
  
  DropdownMenu(String label,int x,int y,int w,int h){
    this.label=label; this.x=x; this.y=y; this.w=w; this.h=h;
    this.id=""; items=new ArrayList<DropdownItem>();
  }
  
  void addItem(String lbl, Runnable action){ items.add(new DropdownItem(lbl,action)); }
  
  void display(){
    boolean hover=mouseX>=x&&mouseX<=x+w&&mouseY>=y&&mouseY<=y+h;
    if(hover||isOpen){ fill(70,130,180); stroke(100,160,220); strokeWeight(2);} 
    else { fill(50,60,70); stroke(80,90,100); strokeWeight(1);} 
    rect(x,y,w,h,8);
    fill(255); textAlign(LEFT,CENTER); 
    textSize(24); 
    text(label,x+15,y+h/2);
    fill(255); triangle(x+w-25,y+h/2-5,x+w-10,y+h/2-5,x+w-17.5,y+h/2+8);
    if(isOpen){
      // Position dropdown below ALL menu buttons
      // Calculate position based on menu structure:
      // First row (dropdowns): y=20, height=70
      // Second row (buttons): y=20+70+10=100, height=40
      // Dropdown should appear at: 100+40+5=145
      int dropdownY = 145; 
      int itemHeight = 50; 
      int dropdownHeight = items.size() * itemHeight + (hasSlider ? 100 : 0); 
      
      // Draw dropdown background
      fill(40, 45, 50, 240);
      stroke(80, 90, 100);
      strokeWeight(1);
      rect(x, dropdownY, w, dropdownHeight, 0, 0, 8, 8);
      
      // Draw items directly without extra padding
      int itemY = dropdownY;
      for(DropdownItem item : items) {
        boolean itemHover = mouseX >= x && mouseX <= x + w && 
                           mouseY >= itemY && mouseY <= itemY + itemHeight;
        
        if(itemHover) {
          fill(70, 130, 180, 150);
          noStroke();
          rect(x, itemY, w, itemHeight);
        }
        
        fill(255);
        textAlign(LEFT, CENTER);
        textSize(20); 
        text(item.label, x + 20, itemY + itemHeight/2);
        
        itemY += itemHeight;
      }
      
      if(hasSlider) {
        slider.y = itemY + 10;
        slider.display();
      }
    }
  }
  
  boolean checkHeaderClick() {
    if(mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) {
      isOpen = !isOpen;
      return true;
    }
    return false;
  }
  
  boolean checkItemsClick() {
    if(!isOpen) return false;
    
    // Match the dropdownY position from display()
    int dropdownY = 145; // Match adjusted position
    int itemHeight = 50; // Match adjusted height
    int itemY = dropdownY;
    
    for(DropdownItem item : items) {
      if(mouseX >= x && mouseX <= x + w && 
         mouseY >= itemY && mouseY <= itemY + itemHeight) {
        item.action.run();
        return true;
      }
      itemY += itemHeight;
    }
    return false;
  }
}

// DropdownItem class
class DropdownItem {
  String label; 
  Runnable action;
  
  DropdownItem(String lbl, Runnable act) { 
    label = lbl; 
    action = act; 
  }
}

// MenuButton class
class MenuButton {
  int x, y, w, h; 
  String label; 
  Runnable action; 
  boolean isHovered = false;
  
  MenuButton(String lbl, int x, int y, int w, int h, Runnable act) { 
    label = lbl; 
    this.x = x; 
    this.y = y; 
    this.w = w; 
    this.h = h; 
    action = act; 
  }
  
  void display() { 
    isHovered = mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h;
    if(isHovered) {
      fill(70, 130, 180); 
      stroke(100, 160, 220); 
      strokeWeight(2);
    } else { 
      fill(50, 60, 70); 
      stroke(80, 90, 100); 
      strokeWeight(1);
    } 
    rect(x, y, w, h, 8); 
    fill(255); 
    textAlign(CENTER, CENTER); 
    textSize(18); 
    text(label, x + w/2, y + h/2);
  }
  
  boolean checkClick() { 
    if(mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) { 
      action.run(); 
      return true;
    } 
    return false; 
  }
}

// MenuSlider class
class MenuSlider {
  int x, y, w, h; 
  String label; 
  float minVal, maxVal, currentVal; 
  boolean isDragging = false; 
  Consumer<Float> action;
  
  MenuSlider(String lbl, int x, int y, int w, int h, float min, float max, float cur, Consumer<Float> act) {
    label = lbl; 
    this.x = x; 
    this.y = y; 
    this.w = w; 
    this.h = h; 
    minVal = min; 
    maxVal = max; 
    currentVal = cur; 
    action = act;
  }
  
  void display() { 
    fill(255); 
    textAlign(LEFT, BOTTOM); 
    textSize(22); 
    text(label + ": " + nfc((int)currentVal), x, y - 10);
    fill(30, 35, 40); 
    stroke(80, 90, 100); 
    strokeWeight(1); 
    rect(x, y, w, h, h/2);
    float pos = map(currentVal, minVal, maxVal, x, x + w);
    fill(70, 130, 180); 
    noStroke(); 
    rect(x, y, pos - x, h, h/2, 0, 0, h/2);
    fill(180, 200, 220); 
    stroke(100, 160, 220); 
    strokeWeight(1); 
    ellipse(pos, y + h/2, h * 2, h * 2);
  }
  
  boolean checkClick() { 
    float pos = map(currentVal, minVal, maxVal, x, x + w);
    if(dist(mouseX, mouseY, pos, y + h/2) < h * 2) { 
      isDragging = true; 
      return true;
    } 
    if(mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) {
      float np = constrain(mouseX, x, x + w);
      currentVal = map(np, x, x + w, minVal, maxVal);
      action.accept(currentVal); 
      isDragging = true; 
      return true;
    }
    return false;
  }
}

// Functional interfaces
interface Consumer<T> { void accept(T value); }
interface Runnable { void run(); }
