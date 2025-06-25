OscIn netIn[2]; 
OscMsg parse;
Gain bus(0.5);
1 => int notecount;

bus => dac;

/*
                                    [q,w,e,r,t,y,u,i,o,p,[,],],
                                    [a,s,d,f,g,h,j,k,l,;,','],
                                    [z,x,c,v,b,n,m,,,.,/]
*/

fun void burst(int key, dur length, int id)
{
    SinOsc note => WinFuncEnv env => Gain send(0.5) => bus;
    key*9.6 => note.freq;
    env.setHann();
    env.attackTime(length);
    env.releaseTime(length);
    //spork ~ dynamic(id);
    env.keyOn();
    length => now;
    env.keyOff();
    length => now;

}
/*
fun void dynamic(int id)
{
    1/notecount => float gainValue;
    while(true)
    {
        if(send.gain() != gainValue)
        {
            (send.gain() - gainValue) * 0.005 + send.gain() => send.gain();
            cherr <= send.gain() <= IO.newline();
        }
    }
}
*/
while(true)
{
    spork ~ burst(Math.random2(24,78),Math.random2f(100,10000)::ms,notecount);
    notecount++;
    Math.random2f(2000,8000)::ms => now;
}