fun float curve(float x, float z)
{
    float y;
    (((1-z)*(0.25*Math.log10(x/5.0)+1))+(z*Math.pow(x/5.0,2))) => y;
    return y;
}

float region;
float spread;

while(true)
{
    -1.0 => float tick;
    -1.0 => float modded_tick;
    for(int i; i < 1000; i++)
    {
        Math.sin(0.1*(i/(2*pi))) => tick;
        tick => modded_tick;
        curve(1.0,0.0) * modded_tick => modded_tick;
        if(i%10 == 0) cherr <= modded_tick  <= "   "  <= tick <= IO.newline(); 
        10::ms => now;
    }
    me.exit();
}