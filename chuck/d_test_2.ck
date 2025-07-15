AmbiMath calculate;
Encode5 enc;
SinOsc sine(267.0);
SinOsc sin2(324.0);
Noise noise;
ResonZ reson;
ResonZ reson2;
reson.Q(1.5);
reson.freq(745.0);
reson.Q(1.5);
reson.freq(968.0);
Gain volume(0.025);
5 => int order;
(order+1)*(order+1) $ int => int n_channels;
float coordinates[n_channels];
float target[n_channels];
int tick;
50 => float time_;
1.0 => float d; // distance
calculate.all(90,0,coordinates,order);
Event Wait;

noise => reson => reson2 => volume => enc;;
sine => reson;
sin2 => reson;

for(int i; i < n_channels; i++)
{
    cherr <= IO.newline();
    cherr <= coordinates[i] <= " ";
    spork ~ interpolator(i, time_);
    enc.chan(i) => dac.chan(i);
}

fun void interpolator(int id, float time_) // interpolate through the coordinates
{
    while(true)
    {
        Wait => now; // hey it's time to go
        // findHighestMember(target) => float highest;
        // Math.pow(highest,4) => float highest_pow;
        for(int i; i < time_; i++) 
        { // do it 
            ((target[id] - coordinates[id])) * i/time_ +=> coordinates[id]; // small steps my friend
            // cherr <= coordinates[id] <= IO.newline();
            enc.seti(coordinates[id],id); // we wouldn't be doing any of this if we didn't have this line
            (1/time_)::ms => now; // small (time) steps my friend
        }    
    }
}

fun float findHighestMember(float array[])
{
    float tempSort[array.size()];
    array @=> tempSort;
    for(int i; i < array.size(); i++)
    {
        Math.fabs(tempSort[i]) => tempSort[i];
    }
    tempSort.sort();
    return tempSort[array.size()-2]; // return second highest because W will always be 1
}

while(true)
{
    Math.fabs(Math.sin(0.1*(tick/(2*pi)))) => d;
    //cherr <= d <= IO.newline();
    calculate.all(d*360.0,0,target,order);
    // cherr <= findHighestMember(target) <= IO.newline();
    time_::ms => now;
    Wait.broadcast();
    tick++;
}
