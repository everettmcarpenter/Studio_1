OscIn netIn[2]; 
OscMsg parse;
Gain bus(0.5);
1 => int notecount;

int port;
if(!me.args()) me.exit();
me.arg(0) => Std.atoi => port;
for(int i; i < netIn.size(); i++)
{
    netIn[i].port(port);
}

netIn[0].addAddress("/keydown");
netIn[1].addAddress("/keyup");
cherr <= "Listening on: " <= port <= IO.newline();
bus => dac;

/*
    [q,w,e,r,t,y,u,i,o,p,[,],],
    [a,s,d,f,g,h,j,k,l,;,','],
    [z,x,c,v,b,n,m,,,.,/]
*/

fun void burst(int key)
{
    1000::ms => dur length;
    SinOsc note => WinFuncEnv env => Gain send(0.5) => bus;
    key+24 => Std.mtof => note.freq;
    env.setHann();
    env.attackTime(length);
    env.releaseTime(length);
    //spork ~ dynamic(id);
    env.keyOn();
    length => now;
    env.keyOff();
    length => now;
}

fun void keyOn()
{
    int key;
    while( true )
    {
        // wait for mail
        netIn[0] => now;

        // did you get mail?
        while( netIn[0].recv(parse) )
        {
            parse.getString(0) => string name;
            parse.getInt(1) => int tInt;
            if(tInt <= 27 && tInt >= 16) {cherr <= tInt <= " ";}
            else if(tInt <= 40 && tInt >= 30) {cherr <= tInt <= " ";}
            else if(tInt <= 53 && tInt >= 44) {cherr <= tInt <= " ";}
            spork ~ burst(tInt);
        }
    }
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
spork ~ keyOn();
while(true)
{
    Math.random2f(2000,8000)::ms => now;
}