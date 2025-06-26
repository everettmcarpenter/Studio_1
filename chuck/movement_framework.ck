/*
*
* NOTES: Do I want to convert this point mass class to be cartesian? it may get rid of trig functions, therefore making life easier
*        Calculate.all in the movement() is NOT working properly. fix it everett
*
*/
class PointMass {
    float direction; // direction
    float elevation; // elevation
    float radius; // radius
    float v_direction; // velocity of direction
    float v_elevation; // velocity of elevation
    float v_radius; // velocity of radius (yes)
    fun void update(float d_t) { // update all components according to their respective velocities and time specified
        d_t / 1000 => d_t; // convert ms to s
        v_direction * d_t +=> direction;  // calculate raw values first
        v_elevation * d_t +=> elevation;
        v_radius * d_t +=> radius;
        if(direction > (2*pi)) (2*pi) -=> direction; // test them to be within desired space (adjust here for 2D or 3D)
        else if(direction < 0) (2*pi) +=> direction;
        if(elevation > (2*pi)) (2*pi) -=> elevation;
        else if(elevation < 0) (2*pi) +=> elevation;
        if(radius > (2*pi)) (2*pi) -=> radius;
        else if(radius < 0) (2*pi) +=> radius;
    }
}

400 => int m_time; // timing (milliseconds)
int objects; // objects
if(me.args() == 1) {me.arg(0) => Std.atoi => objects;} // how many of the dudes// pull what order from args
else if (!me.args()) { cherr <= "Input arguments needed" <= IO.newline(); me.exit();} // if nothing, exit program
AmbiMath Calculate; // spherical harmonics library by your's truely
Encode4 Encoder[objects]; // basic ambisonic encoder by your's truely
PointMass Object[objects]; // point mass objects
Event Wait[objects]; // wait !
float targetcoordinates[objects][25]; // what we want to be 
float coordinates[objects][25]; // what we are

fun float degreeRad(float angle) { // degree to rad
    return angle*(pi/180);
}

fun float radDegree(float rad) { // rad to degree
    return rad*(180/pi);
}

fun void movement(int id, int time_to) { // calculate placement based on time "passed" and current velocity 
    float scale; // use radius as a scalar value
    while(true) {
        if(time_to == 0) me.exit(); // i don't want to divide by zero do i?
        Object[id].update(time_to); // calculate
        Math.fabs(Math.sin(Object[id].radius)) => scale; // find the "scale" 
        Calculate.all(Math.sin(scale * Object[id].direction))),radDegree(Math.fabs(Math.sin(scale * Object[id].elevation))),targetcoordinates[id],4); // these arguments are so ugly... basically all the info needed to make a spherical harmonic
        // as for ^ that guy, we are essentially taking 
        Wait[id].broadcast(); // everyone who was waiting on me, go ahead and do your thing
        time_to::ms => now; // alright now we can pass the time
        // cherr <= radDegree(Object[id].direction) <= " " <= radDegree(Object[id].elevation) <= " " <= radDegree(Object[id].radius) <= IO.newline();
    }
}

fun void interpolator(int object, int id, int time_) // interpolate through the coordinates
{
    while(true)
    {
        Wait[object] => now; // hey it's time to go
        for(int i; i < time_; i++) { // do it 
            ((targetcoordinates[object][id] - coordinates[object][id])) * i/time_ +=> coordinates[object][id]; // small steps my friend
            Encoder[object].seti(coordinates[object][id],id); // we wouldn't be doing any of this if we didn't have this line
            (1/time_)::ms => now; // small (time) steps my friend
        }    
    }
}

for(int i; i < Object.size(); i++) {
    Math.random2f(-5.0,5.0) => Object[i].v_direction; // idk just move randomly
    Math.random2f(-5.0,5.0) => Object[i].v_elevation;
    Math.random2f(-5.0,5.0) => Object[i].v_radius;
    spork ~ movement(i, m_time); // shoot out some threads, they'll take care of the movement
}

for(int i; i < coordinates.size(); i++)
{
    for(int j; j < coordinates[i].size(); j++)
    {
        spork ~ interpolator(i,j,m_time); // interpolator for EVERY coordinate, YES we're doing that
    }
}

while(true) {
    10::ms => now; // just chug along
}