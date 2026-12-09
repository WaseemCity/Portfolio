// Each boat is a meetup with a friend
// flow of the river is chronological order
// row = where I know them from (Primary, Secondary, College, University)
// sail shape    = where I saw them (triangle = Campus, square = Gym)
// Hover the mouse over a boat to see who it is.

// Variables
int numBoats;
Boat[] boats;
// an array that will hold all the Boat objects

// the data from the csv file one array per column
String[] dates;
String[] initials;
String[] locations;
String[] origins;
int[] dayNumbers; // the date turned into a number (so it can be placed on the river)

int minDay;
int maxDay;
String firstDate;
String lastDate;

float leftEdge = 140;
float rightEdge = 1150;
float laneTop = 110;
float laneHeight = 110;
float pixelsPerDay;
// how far apart one day is on screen

// the setup runs once
void setup() {
  size(1200, 640);

  // loading the csv file
  Table table = loadTable("Data.csv", "header");
  numBoats = table.getRowCount();

  dates = new String[numBoats];
  initials = new String[numBoats];
  locations = new String[numBoats];
  origins = new String[numBoats];
  dayNumbers = new int[numBoats];

  // 2. copy each row of the table into our arrays
  for (int i = 0; i < numBoats; i++) {
    dates[i] = table.getString(i, 0).trim();       // column 0 = date
    initials[i] = table.getString(i, 1).trim();    // column 1 = friend_initials
    locations[i] = table.getString(i, 2).trim();   // column 2 = location
    origins[i] = table.getString(i, 3).trim();     // column 3 = origin

    // dates look like 05/10/2026: letters 0-1 are the day, letters 3-4 are the month
    int dayOfMonth = int(dates[i].substring(0, 2));
    int month = int(dates[i].substring(3, 5));

    if (month == 10) {
      dayNumbers[i] = dayOfMonth;          // October days: 1 to 31
    } else if (month == 11) {
      dayNumbers[i] = 31 + dayOfMonth;     // November comes after October's 31 days
    } else {
      dayNumbers[i] = 61 + dayOfMonth;     // December
    }
  }

  // 3. find the first and last day in the data
  minDay = dayNumbers[0];
  maxDay = dayNumbers[0];
  firstDate = dates[0];
  lastDate = dates[0];
  for (int i = 1; i < numBoats; i++) {
    if (dayNumbers[i] < minDay) {
      minDay = dayNumbers[i];
      firstDate = dates[i];
    }
    if (dayNumbers[i] > maxDay) {
      maxDay = dayNumbers[i];
      lastDate = dates[i];
    }
  }
  pixelsPerDay = (rightEdge - leftEdge) / (maxDay - minDay);

  // 4. make one Boat object for every row
  boats = new Boat[numBoats];
  for (int i = 0; i < numBoats; i++) {

    // if other boats are in the same lane on the same day, stack this one lower
    int slot = 0;
    for (int j = 0; j < i; j++) {
      if (origins[j].equals(origins[i]) && dayNumbers[j] == dayNumbers[i]) {
        slot = slot + 1;
      }
    }

    boats[i] = new Boat(dates[i], initials[i], locations[i], origins[i], dayNumbers[i] - minDay, slot);
  }
}

void draw() {
  drawRiver();

  // draw every boat, and remember which one the mouse is over
  int hovered = -1;
  for (int i = 0; i < numBoats; i++) {
    boats[i].draw();
    if (boats[i].isMouseOver()) {
      hovered = i;
    }
  }

  drawLabels();

  if (hovered != -1) {
    drawTooltip(boats[hovered]);
  }
}
//methods
// turns an origin name into a lane number (0 = top lane)
int laneOf(String origin) {
  if (origin.equals("Primary")) {
    return 0;
  } else if (origin.equals("Secondary")) {
    return 1;
  } else if (origin.equals("College")) {
    return 2;
  } else {
    return 3;   // University
  }
}

// gives each lane its own colour
color colourOf(int lane) {
  if (lane == 0) {
    return color(255, 205, 70);    // yellow
  } else if (lane == 1) {
    return color(255, 110, 90);    // coral
  } else if (lane == 2) {
    return color(190, 130, 255);   // purple
  } else {
    return color(90, 230, 170);    // green
  }
}

void drawRiver() {
  background(12, 30, 55);

  // four lanes of water
  for (int lane = 0; lane < 4; lane++) {
    float top = laneTop + lane * laneHeight;

    noStroke();
    if (lane % 2 == 0) {
      fill(22, 75, 125);
    } else {
      fill(18, 62, 108);
    }
    rect(leftEdge - 30, top, rightEdge - leftEdge + 60, laneHeight);

    // wavy lines that moveframecount goes up by 1 every frame
    stroke(255, 255, 255, 60);
    strokeWeight(2);
    for (int w = 1; w <= 3; w++) {
      for (float px = leftEdge - 30; px < rightEdge + 30; px = px + 6) {
        float py = top + w * 28 + sin(px * 0.03 - frameCount * 0.05) * 5;
        point(px, py);
      }
    }
  }
}

void drawLabels() {
  noStroke();

  // title
  fill(255);
  textAlign(LEFT, BASELINE);
  textSize(26);
  text("River of Friends", 30, 45);
  fill(200, 220, 240);
  textSize(14);
  text(numBoats + " friends I saw between " + firstDate + " and " + lastDate + " (hover over a boat)", 30, 70);

  // key for sail shapes
  fill(255);
  triangle(880, 38, 880, 50, 890, 50);
  text("Campus", 898, 50);
  rect(990, 38, 10, 10);
  text("Gym", 1008, 50);

  // lane names on the left, in the lane colour
  String[] laneNames = {"Primary", "Secondary", "College", "University"};
  textSize(16);
  for (int lane = 0; lane < 4; lane++) {
    fill(colourOf(lane));
    text(laneNames[lane], 20, laneTop + lane * laneHeight + laneHeight / 2);
  }

  // dates along the bottom
  fill(200, 220, 240);
  textSize(13);
  textAlign(CENTER, BASELINE);
  float axisY = laneTop + 4 * laneHeight + 25;
  text(firstDate, leftEdge, axisY);
  text(lastDate, rightEdge, axisY);
}

void drawTooltip(Boat b) {
  fill(0, 200);
  stroke(255);
  strokeWeight(1);
  rect(mouseX + 15, mouseY + 15, 150, 65, 6);

  fill(255);
  noStroke();
  textAlign(LEFT, TOP);
  textSize(14);
  text(b.initials + "\n" + b.date + "\n" + b.location + ", " + b.origin, mouseX + 25, mouseY + 22);
}

// The class
// Every friend becomes one boat
class Boat {
  String date, initials, location, origin;
  PVector position;   // where the boat sits on the screen
  color colour;       // the colour of its sail

  // the constructor: runs when we write "new Boat(...)"
  Boat(String d, String who, String where, String from, int day, int slot) {
    date = d;
    initials = who;
    location = where;
    origin = from;

    int lane = laneOf(origin);
    colour = colourOf(lane);

    float x = leftEdge + day * pixelsPerDay;           // the date decides left/right
    float y = laneTop + lane * laneHeight + 30 + slot * 20;  // the origin decides the lane
    position = new PVector(x, y);
  }

  // draws the boat
  void draw() {
    float bob = sin(frameCount * 0.05 + position.x) * 3;   // makes the boat float up and down
    float x = position.x;
    float y = position.y + bob;

    // hull
    noStroke();
    fill(70, 45, 30);
    arc(x, y, 20, 10, 0, PI);

    // mast
    stroke(255);
    strokeWeight(1.5);
    line(x, y, x, y - 14);

    // sail: colour = origin, shape = location
    noStroke();
    fill(colour);
    if (location.equals("Gym")) {
      rect(x + 1, y - 14, 9, 9);
    } else {
      triangle(x + 1, y - 14, x + 1, y - 4, x + 11, y - 4);
    }
  }

  // is the mouse close to this boat?
  boolean isMouseOver() {
    return dist(mouseX, mouseY, position.x, position.y - 6) < 12;
  }
}