AmbiMath am;

for(int j; j < 8; j++)
{   
    am.all(65.0*j,pi*j,1) @=> float coordinate[];

    for(int i; i < coordinate.size(); i++)
    {
        cherr <= coordinate[i] <= " ";
    }

    cherr <= IO.newline() <= "X: " <= am.x(coordinate[3], coordinate[1], coordinate[2]) <= IO.newline();
}