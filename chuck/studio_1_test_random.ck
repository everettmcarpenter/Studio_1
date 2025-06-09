AmbiMath math; // math lib
FileIO fio; // file i/o
StringTokenizer tokenizer; // tokens
string line; // store lines
string hash; // store hash
int order; // order
if(me.args()) me.arg(1) => Std.atoi => order; // pull what order from args
else { cherr <= "Input arguments needed" <= IO.newline(); me.exit();} // if nothing, exit program
float speakerDirection[]; // speaker direction
float speakerElevation[]; // speaker elevation
float speakerCoefficients[]; // array for speaker coefficients
if(!fio.open("St1 AED coordinates.csv", FileIO.READ)) { cherr <= "Error opening file" <= IO.newline(); me.exit(); } // open file, if theres a problem, exit

while(fio.more())
{
    float temp;
    fio.readLine() => line;
    tokenizer.set(line);
    while(tokenizer.more())
    {
       tokenizer.next() => hash;
       cherr <= hash <= IO.newline();
       /// if(hash != ",") { hash => Std.atof => temp; }
       // cherr <= temp <= IO.newline();
    }
}