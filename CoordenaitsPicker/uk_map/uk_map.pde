import javax.swing.JOptionPane;
import processing.event.MouseEvent;
import processing.awt.PSurfaceAWT;  // for AWT sketches
import java.awt.Frame;

PImage ukMap;

// Zoom & pan controls
float zoomFactor = 1.0;
float offsetX = 0;
float offsetY = 0;

// Track dragging
float lastMouseX, lastMouseY;
boolean dragging = false;

// Scale map to fit window at start
float mapFitFactor = 1.0;

// City database
HashMap<String, PVector> cityPositions = new HashMap<String, PVector>();

void setup() {
  size(600, 700, P3D);        // P3D can use NEWT or AWT underneath
  surface.setTitle("Coordinate Picker");
  centerWindow();

  ukMap = loadImage("uk_map.jpg");
  imageMode(CENTER);
  textSize(20);

  if (ukMap != null) {
    mapFitFactor = min((float) width / ukMap.width, (float) height / ukMap.height);
    zoomFactor = mapFitFactor;  // Start fully visible
  }
}

void draw() {
  background(200);

  // Apply pan & zoom
  pushMatrix();
  translate(width / 2, height / 2);
  scale(zoomFactor);
  translate(offsetX, offsetY);

  if (ukMap != null) image(ukMap, 0, 0);

  // Draw markers
  for (String city : cityPositions.keySet()) {
    PVector pos = cityPositions.get(city);
    fill(255, 0, 0);
    float markerSize = 10 / zoomFactor;       // keep marker ~10 px on screen
    ellipse(pos.x, pos.y, markerSize, markerSize);
    fill(0);
    text(city, pos.x + 12 / zoomFactor, pos.y);
  }
  popMatrix();

  // HUD
  fill(0);
  text("Mouse wheel = zoom, drag = pan\nClick to add a city", 10, 30);
}

/**********************************************/
/*                CONTROLS                    */
/**********************************************/

// Smooth mouse‑wheel zooming
void mouseWheel(MouseEvent e) {
  float scroll = e.getCount();      // negative = wheel up
  float factor = 1 - scroll * 0.05; // 5% per notch
  zoomFactor *= factor;
  zoomFactor = constrain(zoomFactor, mapFitFactor * 0.2, mapFitFactor * 20);
}

// Begin drag
void mousePressed() {
  if (mouseButton == LEFT) {
    dragging = true;
    lastMouseX = mouseX;
    lastMouseY = mouseY;
  }
}

// Update pan while dragging
void mouseDragged() {
  if (dragging) {
    float dx = (mouseX - lastMouseX) / zoomFactor;
    float dy = (mouseY - lastMouseY) / zoomFactor;
    offsetX += dx;
    offsetY += dy;
    lastMouseX = mouseX;
    lastMouseY = mouseY;
  }
}

void mouseReleased() {
  dragging = false;
}

// Add city on (non‑drag) click
void mouseClicked() {
  if (!dragging && mouseButton == LEFT) {
    float localX = (mouseX - width / 2) / zoomFactor - offsetX;
    float localY = (mouseY - height / 2) / zoomFactor - offsetY;

    String cityName = promptForCityName();
    if (cityName != null && cityName.trim().length() > 0) {
      cityPositions.put(cityName.trim(), new PVector(localX, localY));
      println("City added: " + cityName + " (" + localX + ", " + localY + ")");
    }
  }
}

// ---------- Helpers ----------
String promptForCityName() {
  // Attempt to get an AWT Frame parent if available
  Frame parentFrame = null;
  Object nativeSurface = surface.getNative();
  if (nativeSurface instanceof PSurfaceAWT.SmoothCanvas) {
    parentFrame = ((PSurfaceAWT.SmoothCanvas) nativeSurface).getFrame();
    if (parentFrame != null) {
      parentFrame.toFront();
      parentFrame.requestFocus();
    }
  }
  // If parentFrame is null (e.g. P3D/GLWindow), fall back to global dialog
  return JOptionPane.showInputDialog(parentFrame, "Enter the name for this city:");
}

void centerWindow() {
  surface.setLocation((displayWidth - width) / 2, (displayHeight - height) / 2);
}
