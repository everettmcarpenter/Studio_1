Shakers pluck;
SndBuf buf;
NRev rev;
rev.mix(0.1);
HPF hp;
hp.Q(0.4);
hp.freq(350.0);
Event wait;
5 => int order;
(order+1)*(order+1) => int n_channels;
float coordinates[n_channels];
float target[n_channels];
float direction;
float elevation;
float z;
Encode5 enc;
AmbiMath library;
Gain volume(0.5);
Gain enc_out(0.5)[n_channels];

buf.read("lowresfilter.wav");
buf.loop(1);
buf.rate(0.5);
buf => hp => rev => volume => enc;

// create our OSC receiver
OscIn oin[2];
// create our OSC message
OscMsg msg;
// use port 6449 (or whatever)
4512 => oin[0].port;
4512 => oin[1].port;
// create an address in the receiver, expect an int and a float
oin[0].addAddress("/encoder1");
oin[1].addAddress("/encoder3");

fun void interpolator(int id, int time_) // interpolate through the coordinates
{
    while(true)
    {
        wait => now; // hey it's time to go
        for(int i; i < time_; i++) { // do it 
            ((target[id] - coordinates[id])) * i/time_ +=> coordinates[id]; // small steps my friend
            enc.seti(coordinates[id],id); // we wouldn't be doing any of this if we didn't have this line
            (1/time_)::ms => now; // small (time) steps my friend
        }    
    }
}

fun void listenDire()
{
    while(true)
    {
        oin[0] => now;
        // drain the message queue
        while( oin[0].recv(msg) )
        {
            // check typetag for specific types
            if( msg.typetag == "f" )
            {
                // expected datatypes: int float
                // (note: as indicated by "if")
                msg.getFloat(0) => direction;
                Std.scalef(direction, 0.0 , 1.0, 0.0, 360.0) => direction;
                // print
                // cherr <= x <= " " <= y <= IO.newline();
                library.all(direction,elevation,target,order);
                wait.signal();
            }
        }
    }
}

fun void listenElev()
{
    while(true)
    {
        oin[1] => now;
        // drain the message queue
        while( oin[1].recv(msg) )
        {
            // check typetag for specific types
            if( msg.typetag == "f" )
            {
                // expected datatypes: int float
                // (note: as indicated by "if")
                msg.getFloat(0) => elevation;
                Std.scalef(elevation, 0.0 , 1.0, 0.0, 360.0) => elevation;
                library.all(direction,elevation,target,order);
                wait.signal();
            }
        }
    }
}

for(int i; i < n_channels; i++)
{
    spork ~ interpolator(i,100);
    enc.chan(i) => enc_out[i] => dac.chan(i);
}

spork ~ listenElev();
spork ~ listenDire();

while(true)
{
    /*
    Math.random2(0,11) => float winner;
    Std.mtof(36+Math.random2(0,3)*8+winner) => pluck.freq;
    Math.random2f(0.3,0.9) => pluck.noteOn;
    */
    100::ms => now;
    for(int i; i < 4; i++)
    {
        cherr <= coordinates[i] <= " ";
    }
    cherr <= " " <= direction <= " " <= elevation <= IO.newline();
}