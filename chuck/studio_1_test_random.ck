AmbiMath amath; // math lib
int order; // order
int objects; // objects
if(me.args() == 2) {me.arg(0) => Std.atoi => order; me.arg(1) => Std.atoi => objects;} // how many of the dudes// pull what order from args
else if (!me.args()) { cherr <= "Input arguments needed" <= IO.newline(); me.exit();} // if nothing, exit program
(order+1)*(order+1) => int numStream;
float coordinates[objects][numStream]; // size of coordinate array adjusts based on order provided
float targetcoordinates[objects][numStream]; // coordinates to strive for
Event wait; // wait on this dude
Gain volume(0.9/objects)[numStream]; // input stage placed before encoder, make sum = 0.9
Gain encode[objects][numStream]; // how many objects, and how many audio streams
Gain sum(0.9/objects)[numStream]; // sum all encoders, make total gain of sums = 0.9
MagicSine sine[numStream];
fun void tonechange()
{
    for(int i; i < numStream; i++)
    {
        sine[i].freq(Math.random2f(250,560));
    }
}
for(int i; i < encode.size(); i++) // sum all encoders into their respective streams
{
    for(int j; j < encode[i].size();j ++)
    {
        sine[j] => volume[j] => encode[i][j] => sum[j];
    }
}

fun void interpolator(int object, int id) // interpolate through the coordinates
{
    while(true)
    {
        if(coordinates[object][id] != targetcoordinates[object][id])
        {
            ((targetcoordinates[object][id] - coordinates[object][id]) * 0.05 + coordinates[object][id]) => coordinates[object][id];
            encode[object][id].gain(coordinates[object][id]);
        }
        else 
        {
            cherr <= "waiting on: " <= id <= IO.newline();
            wait => now;
        }
        5::ms => now;
    }
}

for(int i; i < coordinates.size(); i++)
{
    for(int j; j < coordinates[i].size(); j++)
    {
        spork ~ interpolator(i,j);
    }
}

while(true)
{
    for(int i; i < coordinates.size(); i++)
    {
        amath.all(Math.random2f(-1.0,1.0),Math.random2f(-1.0,1.0),Math.random2f(-1.0,1.0),targetcoordinates[i],order);
    }
    wait.signal();
    5000::ms => now;
    tonechange();
    cherr <= IO.newline() <= "********************************" <= IO.newline();
    for(int i; i < encode.size(); i++)
    {
        cherr <= IO.newline() <= "--------------------------------" <= IO.newline();
        for(int j; j < encode[i].size(); j++)
        {
            cherr <= targetcoordinates[i][j] <= " | " <= encode[i][j].gain() <= IO.newline();
        }
        cherr <= IO.newline() <= "--------------------------------" <= IO.newline();
    }
}
