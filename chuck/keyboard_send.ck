Hid hid;
HidMsg msg;
OscOut netOut[2];
OscIn netIn;
OscMsg netMsg;

// identify yourself
string address;
int port;
// device #
0 => int device;

if( !me.args() ) 
{
    cherr <= "Input required, format is [address]:[port]:[hid]" <= IO.newline()
          <= "If no port specified, default to 6449" <= IO.newline()
          <= "If no HID specified, default to 0";
    me.exit();
}
else if( me.args() == 1 )
{
    me.arg(0) => address;
    6449 => port;
}
else if( me.args() == 2 )
{
    me.arg(0) => address;
    me.arg(1) => Std.atoi => port;
}
else if( me.args() == 3 )
{
  me.arg(0) => address;
  me.arg(1) => Std.atoi => port;
  me.arg(2) => Std.atoi => device;
}

// print your identity
cherr <= "You're sending mail to " <= address 
      <= " on port " <= port <= IO.newline();

// open keyboard (get device number from command line)
if( !hid.openKeyboard( device ) ) me.exit();
cherr <= "keyboard '" <= hid.name() <= "' ready" <= "" <= IO.newline();

for(int i; i < netOut.size(); i++)
{
    netOut[i].dest(address,port);
}

fun void keySend(string name)
{
    while(true)
    {
        hid => now;
        while(hid.recv(msg))
        {
            if(msg.isButtonDown())
            {
                netOut[0].start("/keydown");
                name => netOut[0].add;
                msg.which => netOut[0].add;
                netOut[0].send();
            }
            else if(msg.isButtonUp())
            {
                netOut[1].start("/keyup");
                name => netOut[1].add;
                msg.which => netOut[1].add;
                netOut[1].send();
            }
        }
    }
}

spork ~ keySend("Johann");

while(true)
{
    if( msg.isButtonDown() )
    {
        if( msg.ascii == 27 )
        {
            cherr <= "exiting";
            300::ms => now;
            cherr <= " . ";
            300::ms => now;
            cherr <= " . ";
            300::ms => now;
            cherr <= " . " <= IO.newline();
            me.exit();
        }
    }
    10::ms => now;
}