#include <iostream>
#include <climits>
#include <cfloat>

using namespace std;

static void pause() {
    // page: 12
    cout << "BREAK" << '\n';
}

static void allTyps() {
    // page: 18

    bool booleanValue;

    // 8 bit
    char singleCharSingleQuoted;

    // charts
    char16_t demo2;
    char32_t demoooo;
    wchar_t widtCharacter; // 16 bit

    // integers
    short shortNumber_16bits = -12222;
    int interger_16bits;
    long longInteger_32bits;

    long long longLongInterger_64bits = 213243214;

    // for floating point values
    // single precision float value => 6 significant digits
    float singlePrecisionFloat;

    // double precision float, 10 significant digits
    double doublePrecisionFloat;

    // 10 significant digits
    long double extendedPrecisionFloatingPoint;
}

static void showLimitsOfDataTypes() {
    // page: 18
    cout << "int max " << INT_MAX << '\n';
    cout << "int min" << INT_MIN << '\n';
    cout << "unsigned int max " << UINT_MAX << '\n';
    cout << "short min " << SHRT_MIN << '\n';
    cout << "short max " << SHRT_MAX << '\n';
    cout << "unsinged short max " << USHRT_MAX << '\n';
    cout << "double max " << DBL_MAX << '\n';
    cout << "double min " << DBL_MIN << '\n';
    cout << "float epsilon" << FLT_EPSILON << '\n';

    cout << "------------- other types --------------" << '\n';
    cout << sizeof(unsigned int) << '\n';
    cout << sizeof(int) << '\n';
    cout << sizeof(unsigned short) << '\n';
    cout << sizeof(long long) << '\n';
}

static void escapedString() {
    cout << "\nthis is \t a string \n\t\t with \"many\" escape sequences!!! \n";
}

int main() {
    // current page : 32

    return 0;
}
