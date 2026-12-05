/*******************************************
 * Автор:   Меньшиков Максим               *
 * Задание: Линейные алгоритмы             *
 * Вариант: 7                              *
 ******************************************/
#include <cmath>
#include <iomanip>
#include <iostream>

using namespace std;

int main() {
  const double pi = acos(-1.0);
  double side;
  double triangleRadius;
  double pentagonRadius;
  double octagonRadius;
  double decagonRadius;
  double octagonRadiusCheck;

  cin >> side;

  triangleRadius = side * sqrt(3.0) / 3.0;
  pentagonRadius = side * sqrt(1.0 / 2.0 + sqrt(5.0) / 10.0);
  octagonRadius = side * sqrt(1.0 + sqrt(2.0) / 2.0);
  decagonRadius = side / 2.0 * (1.0 + sqrt(5.0));
  octagonRadiusCheck = side / (2.0 * sin(pi / 8.0));

  cout << fixed << setprecision(6)
       << "Triangle: " << triangleRadius << '\n'
       << "Pentagon: " << pentagonRadius << '\n'
       << "Octagon: " << octagonRadius << '\n'
       << "Decagon: " << decagonRadius << '\n'
       << "Octagon check: " << octagonRadiusCheck << '\n';

  return 0;
}

