/*
*
* NOTES: Do I want to convert this point mass class to be cartesian? it may get rid of trig functions, therefore making life easier
*        Calculate.all in the movement() is NOT working properly. fix it everett
*
*/
class PointMass 
{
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

100 => int m_time; // timing (milliseconds)
int n_objects; // n_objects
if(me.args() == 1) {me.arg(0) => Std.atoi => n_objects;} // how many of the dudes// pull what order from args
else if (!me.args()) { cherr <= "Input arguments needed" <= IO.newline(); me.exit();} // if nothing, exit program
AmbiMath Calculate; // spherical harmonics library by your's truely
Encode2 Encoder[n_objects]; // basic ambisonic encoder by your's truely
Gain decoder[9][9]; // big decode block, 8 rows of 9, each row is a coordinate (x,y,z,w,r,s,t,u,v)
Gain scale[9][n_objects];
Gain speakerSum(0.05)[9];
[45.0,0.0,-315.0,-270.0,-225.0,-180.0,-135.0,-90.0,0.0] @=> float speakAngles[]; // hardcoded speaker angles, adjust if needed.
PointMass mass[n_objects]; // point mass n_objects
Event Wait[n_objects]; // wait !
float targetcoordinates[n_objects][25]; // what we want to be 
float coordinates[n_objects][25]; // what we are
float s_coefficients[9][9]; // decoders
SinOsc sin[n_objects];
SndBuf buffers[n_objects];
JCRev rev[n_objects];
dur attackTimes[n_objects];
dur releaseTimes[n_objects];
WinFuncEnv env[n_objects];
for(int i; i < n_objects; i++)
{
    buffers[i].read("playbackpiece.wav");
    rev[i].mix(0.05);
    buffers[i] => rev[i] => Encoder[i];
    Math.random2f(0.98765, 1.0)*0.25 => buffers[i].rate;
    buffers[i].loop(1);
    Math.random2f(500,2000)::ms => attackTimes[i];
    Math.random2f(500,2000)::ms => releaseTimes[i];
    attackTimes[i] => env[i].attackTime;
    releaseTimes[i] => env[i].releaseTime;
    Math.random2f(-180,180) => mass[i].direction;
}

fun void onOff(int id)
{
    while(true)
    {        
        env[id].keyOn();
        attackTimes[id] => now;
        // cherr <= " " <= env[id].windowValue();
        env[id].keyOff();
        releaseTimes[id] => now;
        Math.random2f(568,984)::ms => now;
        // cherr <= " " <= env[id].windowValue();
    }
}

fun void speakerCoefficient(int order, int speakNum, float direction, float elevation)
{
    float tempCoeff[9];
    Calculate.all(direction, elevation, tempCoeff, order);
    for(int i; i < tempCoeff.size(); i++)
    {
        tempCoeff[i] => decoder[i][speakNum].gain;
        // cherr <= " " <= decoder[i][speakNum].gain();
    }
}

fun float degreeRad(float angle) 
{ // degree to rad
    return angle*(pi/180);
}

fun float radDegree(float rad) 
{ // rad to degree
    return rad*(180/pi);
}

fun void movement(int id, int time_to) 
{ // calculate placement based on time "passed" and current velocity 
    float scale; // use radius as a scalar value
    while(true) {
        if(time_to == 0) me.exit(); // i don't want to divide by zero do i?
        mass[id].update(time_to); // calculate
        Math.fabs(Math.sin(mass[id].radius)) => scale; // find the "scale" 
        Calculate.all(radDegree(mass[id].direction),radDegree(mass[id].elevation),targetcoordinates[id],4); // these arguments are so ugly... basically all the info needed to make a spherical harmonic
        // as for ^ that guy, we are essentially taking 
        Wait[id].broadcast(); // everyone who was waiting on me, go ahead and do your thing
        time_to::ms => now; // alright now we can pass the time
        // cherr <= radDegree(mass[id].direction) <= " " <= radDegree(mass[id].elevation) <= " " <= radDegree(mass[id].radius) <= IO.newline();
        //cherr <= Calculate.x(radDegree(mass[id].direction),radDegree(mass[id].elevation)) <= " " <= Calculate.y(radDegree(mass[id].direction),radDegree(mass[id].elevation)) <= " " <= Calculate.z(radDegree(mass[id].direction),radDegree(mass[id].elevation)) <= IO.newline();
    }
}

fun void interpolator(int mass, int id, int time_) // interpolate through the coordinates
{
    while(true)
    {
        Wait[mass] => now; // hey it's time to go
        for(int i; i < time_; i++) { // do it 
            ((targetcoordinates[mass][id] - coordinates[mass][id])) * i/time_ +=> coordinates[mass][id]; // small steps my friend
            Encoder[mass].seti(coordinates[mass][id],id); // we wouldn't be doing any of this if we didn't have this line
            (1/time_)::ms => now; // small (time) steps my friend
        }    
    }
}

for(int i; i < mass.size(); i++) {
    (1.0*Math.random2f(-1.5,2.0)) => mass[i].v_direction; // idk just move randomly
    0 => mass[i].v_elevation;
    0 => mass[i].v_radius;
    spork ~ movement(i, m_time); // shoot out some threads, they'll take care of the movement
}

for(int i; i < n_objects; i++)
{
    spork ~ onOff(i);
}

for(int i; i < decoder[0].size(); i++) // let us patch our ambisonic ecosystem
{
    speakerCoefficient(2, i, speakAngles[i], 0);
    for(int j; j < Encoder.size(); j++)
    {
        for(int g; g < decoder.size(); g++) 
        {
            (1.0/(n_objects*n_objects)) => scale[g][j].gain;
            Encoder[j].chan(g) => scale[g][j] => decoder[g][i] => speakerSum[i];
        }
    }
}

for(int i; i < Encoder[0].chans(); i++) // audio patch
{
    speakerSum[i] => dac.chan(i);
}
speakerSum[0] => dac.chan(8); // in the spatial sound lab, we have a sub on this channel, feel free to get rid of this if desired

for(int i; i < coordinates.size(); i++)
{
    for(int j; j < coordinates[i].size(); j++)
    {
        spork ~ interpolator(i,j,m_time); // interpolator for EVERY coordinate, YES
    }
}

while(true) 
{
    Wait[0] => now; // just chug along
    for(int i; i < 8; i++)
    {
        if(i == 0 || i == 5)
        {
            for(int j; j < 5; j++)
            {
                // cherr <= Encoder[0].geti(j) <= " "; // just test prints
            }
            // cherr <= IO.newline();
        }
    }
    
}