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
5 => int order;
Math.pow((order+1),2) $ int => int n_channels;
int n_objects; // n_objects
string name; // name of recording
if(me.args() == 2) {me.arg(0) => Std.atoi => n_objects; me.arg(1) => name;} // how many of the dudes and the name of this computed song
else if (me.args() != 2) { cherr <= "Input arguments needed" <= IO.newline(); me.exit();} // if nothing, exit program
0 => int device; // where are you getting HID messages
Hid hi; // keyboard
HidMsg msg; // keyboard reader
["W","Y","Z","X","V","T","R","S","U","Q","O","M","K","L","N","P"] @=> string letters[];
AmbiMath Calculate; // spherical harmonics library by your's truely
Encode5 Encoder[n_objects]; // basic ambisonic encoder by your's truely
Gain decoder[n_channels][n_channels]; // big decode block, 8 rows of 9, each row is a coordinate (x,y,z,w,r,s,t,u,v)
Gain scale[n_channels][n_objects]; // scale down encoded
Gain objectScale(1.0/(n_objects*4))[n_objects];
Gain sum(0.1)[n_channels]; // sum for speakers
Gain encSum(1.0/n_objects)[36]; // sum for preDecoding recording
WvOut BFormatRecorder[n_channels][n_objects+1]; // recorder for BFormat (one additional row for a "mixed" recording)
[45.0,0.0,-315.0,-270.0,-225.0,-180.0,-135.0,-90.0,0.0] @=> float speakAngles[]; // hardcoded speaker angles, adjust if needed.
PointMass mass[n_objects]; // point mass n_objects
Event Wait[n_objects]; // wait !
float targetcoordinates[n_objects][n_channels]; // what we want to be 
float coordinates[n_objects][n_channels]; // what we are
float s_coefficients[n_channels][n_channels]; // decoders
SndBuf buffers[n_objects]; // playback device
JCRev rev[n_objects]; // playback "enrichment"
Noise noise;
dur attackTimes[n_objects]; // stored attack times
dur releaseTimes[n_objects]; // store release times
WinFuncEnv env[n_objects]; // envelope
for(int i; i < n_objects; i++)
{
    buffers[i].read("grandjour.wav");
    rev[i].mix(0.05);
    buffers[i] => rev[i] => objectScale[i] => Encoder[i];
    Math.random2f(0.987654,1.0) => buffers[i].rate;
    buffers[i].loop(1);
    2000::ms => attackTimes[i];
    2000::ms => releaseTimes[i];
    attackTimes[i] => env[i].attackTime;
    releaseTimes[i] => env[i].releaseTime;
    for(int j; j < BFormatRecorder.size(); j++)
    {
        Encoder[i].chan(j) => BFormatRecorder[j][i] => blackhole; // plug in
        BFormatRecorder[j][i].wavFilename(j+"_"+name+"_object"+i);
        BFormatRecorder[j][i].record(1);
    }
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
/*
fun void speakerCoefficient(int order, int speakNum, float direction, float elevation)
{
    float tempCoeff[36];
    Calculate.all(direction, elevation, tempCoeff, order);
    for(int i; i < tempCoeff.size(); i++)
    {
        tempCoeff[i] => decoder[i][speakNum].gain;
        // cherr <= " " <= decoder[i][speakNum].gain();
    }
}
*/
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
    0.0+Math.random2f(-1.0,1.0) => mass[i].v_direction; // idk just move randomly
    0.0 => mass[i].v_elevation;
    0 => mass[i].v_radius;
    spork ~ movement(i, m_time); // shoot out some threads, they'll take care of the movement
    spork ~ onOff(i);
}
/*
for(int i; i < decoder[0].size(); i++) // let us patch our ambisonic ecosystem
{
    speakerCoefficient(2, i, speakAngles[i], 0);
    for(int j; j < Encoder.size(); j++)
    {
        for(int g; g < decoder.size(); g++) 
        {
            (1.0/n_objects) => scale[g][j].gain;
            Encoder[j].chan(g) => scale[g][j] => decoder[g][i] => sum[i];
        }
    }
}
*/

for(int i; i < Encoder.size(); i++)
{
    for(int j; j < Encoder[0].chans(); j++)
    {
        Encoder[i].chan(j) => scale[j][i];
    }
}

for(int i; i < BFormatRecorder.size(); i++)
{
    BFormatRecorder[i][n_objects].wavFilename(i+"_"+name+"_mix");
    BFormatRecorder[i][n_objects].record(1);
    for(int j; j < scale[0].size(); j++)
    {
        (1.0/n_objects) => scale[i][j].gain;
        scale[i][j] => encSum[i] => BFormatRecorder[i][n_objects] => blackhole; 
    }
}

for(int i; i < n_channels; i++) // audio patch
{
    encSum[i] => dac.chan(i);
}
if(dac.channels() >= 8) sum[0] => dac.chan(8); // in the spatial sound lab, we have a sub on this channel, feel free to get rid of this if desired

for(int i; i < coordinates.size(); i++)
{
    for(int j; j < coordinates[i].size(); j++)
    {
        spork ~ interpolator(i,j,m_time); // interpolator for EVERY coordinate, YES
    }
}

// open keyboard
if( !hi.openKeyboard( device ) ) me.exit();
<<< "keyboard '" + hi.name() + "' ready", "" >>>;

while(true) 
{
    hi => now;
    while(hi.recv(msg))
    {
        if(msg.isButtonDown())
        { 
            if(msg.key == 79) // right arrow
            {
                for(int i; i < mass.size(); i++)
                {
                    mass[i].v_direction + (mass[i].v_direction/10) + 0.1 => mass[i].v_direction;
                    cherr <= mass[i].v_direction <= IO.newline();
                }
            }
            if(msg.key == 80) // left arrow
            {
                for(int i; i < mass.size(); i++)
                {
                    mass[i].v_direction - (mass[i].v_direction/10) - 0.1 => mass[i].v_direction;
                    cherr <= mass[i].v_direction <= IO.newline();
                }
            }
            if(msg.key == 82) // up arrow
            {
                for(int i; i < mass.size(); i++)
                {
                    mass[i].v_elevation + (mass[i].v_elevation/10) + 0.1 => mass[i].v_elevation;
                    cherr <= mass[i].v_elevation <= IO.newline();
                }
            }
            if(msg.key == 81) // down arrow
            {
                for(int i; i < mass.size(); i++)
                {
                    mass[i].v_elevation - (mass[i].v_elevation/10) - 0.1 => mass[i].v_elevation;
                    cherr <= mass[i].v_elevation <= IO.newline();
                }
            }
            // get out of here (escape)
            if(msg.ascii == 27 )
            {
                <<< "exiting!", "" >>>;
                for(int i; i < BFormatRecorder[0].size(); i++)
                {
                    for(int j; j < BFormatRecorder.size(); j++)
                    {
                        BFormatRecorder[j][i].record(0);
                        BFormatRecorder[j][i].closeFile();
                    }
                }
                me.exit();
            }
        } 
    }
}