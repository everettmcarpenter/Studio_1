class NearField extends Chugraph
{
    inlet => PRCRev early => outlet;
    early.mix(0.01);
}

class FarField extends Chugraph
{
    inlet => LPF lp => Gain atten => NRev late => outlet;
    lp.Q(0.1);
    lp.freq(1050.0);
    late.mix(1.0);
    fun void setFreq(float cutoff)
    {
        cutoff => lp.freq;
    }
    fun void setAtten(float decay)
    {
        Math.pow(Math.fabs(decay-0.35),2) => atten.gain;
    }
    fun float getAtten()
    {
        return atten.gain();
    }
}

0 => int device; // where are you getting HID messages
Hid hi; // keyboard
HidMsg msg; // keyboard reader
SinOsc sine(413.0);
SndBuf buf;
SndBuf buf2;
Encode5 enc;
AmbiMath calculate;
5 => int order;
(order+1)*(order+1) $ int => int n_channels;
NearField near[n_channels];
FarField far[n_channels];
Gain sum(0.25)[n_channels];
float coordinates[n_channels];
float target[n_channels];
int tick;
50 => float time_;
1.0 => float d; // distance
1.0 => float spread; // spread
Event Wait;

buf.read("source.wav");
buf2.read("source.wav");
buf.rate(1.0);
buf.loop(1);
buf.gain(0.5);
buf2.rate(0.7);
buf2.loop(1);
buf2.gain(0.25);

buf => enc;
buf2 => enc;

fun float curve(float x, float z)
{
    float y;
    (((1-z)*(0.25*Math.log10(x/5.0)+1))+(z*Math.pow(x/5.0,2))) => y;
    return y;
}

fun void refreshDistance(float d)
{        
    for(int i; i < far.size(); i++)
    {
        Math.pow(d,4) => d;
        far[i].setAtten(d);
        far[i].gain(Math.fabs(d));
        near[i].gain(1.0-Math.fabs(d));
    }
}

for(int i; i < enc.chans(); i++)
{
    enc.chan(i) => near[i] => sum[i];
    enc.chan(i) => far[i] => sum[i];
    sum[i] => dac.chan(i);
    spork ~ interpolator(i, time_);
}

fun void interpolator(int id, float time_) // interpolate through the coordinates
{
    float region; // order that the coordinate is contained within
    if(id > 0 && id < 4) 1.0 => region;
    if(id >= 4 && id < 8) 2.0 => region;
    if(id >= 8 && id < 15) 3.0 => region;
    if(id >= 15 && id < 24) 4.0 => region;
    if(id >= 24 && id < 35) 5.0 => region;
    while(true)
    {
        Wait => now; // hey it's time to go
        curve(region,spread)*target[id] => target[id];
        cherr <= target[id] <= "   " <= IO.newline();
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

fun void listenHID()
{
    while(true) 
    {
        hi => now;
        while(hi.recv(msg))
        {
            if(msg.isButtonDown())
            { 
                if(msg.key == 79) // right arrow
                {
                    0.05 +=> spread;
                    Math.clampf(spread,0.0,1.0) => spread;
                    cherr <= "spread: " <= spread <= IO.newline();
                }
                if(msg.key == 80) // left arrow
                {
                    0.05 -=> spread;
                    Math.clampf(spread,0.0,1.0) => spread;
                    cherr <= "spread: " <= spread <= IO.newline();
                }
                if(msg.key == 82) // up arrow
                {
                    0.005 +=> d;
                    Math.clampf(d,0.0,1.0) => d;
                    cherr <= "distance" <= d <= IO.newline();
                }
                if(msg.key == 81) // down arrow
                {

                    0.005 -=> d;
                    Math.clampf(d,0.0,1.0) => d;
                    cherr <= "distance" <= d <= IO.newline();
                }
            } 
            refreshDistance(d);
            // cherr <= far[0].gain() <= " " <= near[0].gain() <= " " <= far[0].getAtten() <= IO.newline();
        }
    }
}

// open keyboard
if( !hi.openKeyboard( device ) ) me.exit();
<<< "keyboard '" + hi.name() + "' ready", "" >>>;

spork ~ listenHID();
float lfo;
while(true)
{
    Math.fabs(Math.sin(0.1*(tick/(2*pi)))) => lfo;
    //cherr <= d <= IO.newline();
    calculate.all(lfo*360,0,target,order);
    // cherr <= findHighestMember(target) <= IO.newline();
    time_::ms => now;
    Wait.broadcast();
    tick++;
}