/*
 * PeriodicTable.j
 * ControlsKitchenSink
 *
 * Copyright (c) 2026 Daniel Böhringer, David Richardson
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

@import <Foundation/Foundation.j>


/*
    The chemical elements, as sample data for the Filtering tab. Everyone knows the periodic
    table, so a viewer can judge a filter's result at a glance. The data also has every kind of
    value a filter row edits: text (name, symbol), numbers (atomic number, atomic mass), fixed
    choices (category, state) and a yes or no value (radioactive).

    -   Category follows the common colour groups of a periodic table chart. For the superheavy
        elements (104 and higher), it follows the element's place in the table, because their
        chemistry is barely known.
    -   State is the state at room temperature, 25 °C. It is Unknown from fermium (100) onward,
        because no visible amount of those elements has been made.
    -   Atomic mass is the standard atomic weight, rounded. For an element with no stable
        isotope, it is the mass number of its longest-lived isotope, as tables usually give it.
    -   Radioactive means that the element has no stable isotope. Bismuth counts: its one
        natural isotope decays, though very slowly.
*/

// The categories are global, so that filters in other files can name them.
PeriodicTableAlkaliMetal            = @"Alkali metal";
PeriodicTableAlkalineEarthMetal     = @"Alkaline earth metal";
PeriodicTableTransitionMetal        = @"Transition metal";
PeriodicTablePostTransitionMetal    = @"Post-transition metal";
PeriodicTableMetalloid              = @"Metalloid";
PeriodicTableNonmetal               = @"Nonmetal";
PeriodicTableHalogen                = @"Halogen";
PeriodicTableNobleGas               = @"Noble gas";
PeriodicTableLanthanide             = @"Lanthanide";
PeriodicTableActinide               = @"Actinide";

// Number, symbol, name, category, state, atomic mass.
var PeriodicTableRows = [
    [1, "H", "Hydrogen", PeriodicTableNonmetal, "Gas", 1.008],
    [2, "He", "Helium", PeriodicTableNobleGas, "Gas", 4.0026],
    [3, "Li", "Lithium", PeriodicTableAlkaliMetal, "Solid", 6.94],
    [4, "Be", "Beryllium", PeriodicTableAlkalineEarthMetal, "Solid", 9.0122],
    [5, "B", "Boron", PeriodicTableMetalloid, "Solid", 10.81],
    [6, "C", "Carbon", PeriodicTableNonmetal, "Solid", 12.011],
    [7, "N", "Nitrogen", PeriodicTableNonmetal, "Gas", 14.007],
    [8, "O", "Oxygen", PeriodicTableNonmetal, "Gas", 15.999],
    [9, "F", "Fluorine", PeriodicTableHalogen, "Gas", 18.998],
    [10, "Ne", "Neon", PeriodicTableNobleGas, "Gas", 20.180],
    [11, "Na", "Sodium", PeriodicTableAlkaliMetal, "Solid", 22.990],
    [12, "Mg", "Magnesium", PeriodicTableAlkalineEarthMetal, "Solid", 24.305],
    [13, "Al", "Aluminium", PeriodicTablePostTransitionMetal, "Solid", 26.982],
    [14, "Si", "Silicon", PeriodicTableMetalloid, "Solid", 28.085],
    [15, "P", "Phosphorus", PeriodicTableNonmetal, "Solid", 30.974],
    [16, "S", "Sulfur", PeriodicTableNonmetal, "Solid", 32.06],
    [17, "Cl", "Chlorine", PeriodicTableHalogen, "Gas", 35.45],
    [18, "Ar", "Argon", PeriodicTableNobleGas, "Gas", 39.95],
    [19, "K", "Potassium", PeriodicTableAlkaliMetal, "Solid", 39.098],
    [20, "Ca", "Calcium", PeriodicTableAlkalineEarthMetal, "Solid", 40.078],
    [21, "Sc", "Scandium", PeriodicTableTransitionMetal, "Solid", 44.956],
    [22, "Ti", "Titanium", PeriodicTableTransitionMetal, "Solid", 47.867],
    [23, "V", "Vanadium", PeriodicTableTransitionMetal, "Solid", 50.942],
    [24, "Cr", "Chromium", PeriodicTableTransitionMetal, "Solid", 51.996],
    [25, "Mn", "Manganese", PeriodicTableTransitionMetal, "Solid", 54.938],
    [26, "Fe", "Iron", PeriodicTableTransitionMetal, "Solid", 55.845],
    [27, "Co", "Cobalt", PeriodicTableTransitionMetal, "Solid", 58.933],
    [28, "Ni", "Nickel", PeriodicTableTransitionMetal, "Solid", 58.693],
    [29, "Cu", "Copper", PeriodicTableTransitionMetal, "Solid", 63.546],
    [30, "Zn", "Zinc", PeriodicTableTransitionMetal, "Solid", 65.38],
    [31, "Ga", "Gallium", PeriodicTablePostTransitionMetal, "Solid", 69.723],
    [32, "Ge", "Germanium", PeriodicTableMetalloid, "Solid", 72.630],
    [33, "As", "Arsenic", PeriodicTableMetalloid, "Solid", 74.922],
    [34, "Se", "Selenium", PeriodicTableNonmetal, "Solid", 78.971],
    [35, "Br", "Bromine", PeriodicTableHalogen, "Liquid", 79.904],
    [36, "Kr", "Krypton", PeriodicTableNobleGas, "Gas", 83.798],
    [37, "Rb", "Rubidium", PeriodicTableAlkaliMetal, "Solid", 85.468],
    [38, "Sr", "Strontium", PeriodicTableAlkalineEarthMetal, "Solid", 87.62],
    [39, "Y", "Yttrium", PeriodicTableTransitionMetal, "Solid", 88.906],
    [40, "Zr", "Zirconium", PeriodicTableTransitionMetal, "Solid", 91.224],
    [41, "Nb", "Niobium", PeriodicTableTransitionMetal, "Solid", 92.906],
    [42, "Mo", "Molybdenum", PeriodicTableTransitionMetal, "Solid", 95.95],
    [43, "Tc", "Technetium", PeriodicTableTransitionMetal, "Solid", 98],
    [44, "Ru", "Ruthenium", PeriodicTableTransitionMetal, "Solid", 101.07],
    [45, "Rh", "Rhodium", PeriodicTableTransitionMetal, "Solid", 102.91],
    [46, "Pd", "Palladium", PeriodicTableTransitionMetal, "Solid", 106.42],
    [47, "Ag", "Silver", PeriodicTableTransitionMetal, "Solid", 107.87],
    [48, "Cd", "Cadmium", PeriodicTableTransitionMetal, "Solid", 112.41],
    [49, "In", "Indium", PeriodicTablePostTransitionMetal, "Solid", 114.82],
    [50, "Sn", "Tin", PeriodicTablePostTransitionMetal, "Solid", 118.71],
    [51, "Sb", "Antimony", PeriodicTableMetalloid, "Solid", 121.76],
    [52, "Te", "Tellurium", PeriodicTableMetalloid, "Solid", 127.60],
    [53, "I", "Iodine", PeriodicTableHalogen, "Solid", 126.90],
    [54, "Xe", "Xenon", PeriodicTableNobleGas, "Gas", 131.29],
    [55, "Cs", "Caesium", PeriodicTableAlkaliMetal, "Solid", 132.91],
    [56, "Ba", "Barium", PeriodicTableAlkalineEarthMetal, "Solid", 137.33],
    [57, "La", "Lanthanum", PeriodicTableLanthanide, "Solid", 138.91],
    [58, "Ce", "Cerium", PeriodicTableLanthanide, "Solid", 140.12],
    [59, "Pr", "Praseodymium", PeriodicTableLanthanide, "Solid", 140.91],
    [60, "Nd", "Neodymium", PeriodicTableLanthanide, "Solid", 144.24],
    [61, "Pm", "Promethium", PeriodicTableLanthanide, "Solid", 145],
    [62, "Sm", "Samarium", PeriodicTableLanthanide, "Solid", 150.36],
    [63, "Eu", "Europium", PeriodicTableLanthanide, "Solid", 151.96],
    [64, "Gd", "Gadolinium", PeriodicTableLanthanide, "Solid", 157.25],
    [65, "Tb", "Terbium", PeriodicTableLanthanide, "Solid", 158.93],
    [66, "Dy", "Dysprosium", PeriodicTableLanthanide, "Solid", 162.50],
    [67, "Ho", "Holmium", PeriodicTableLanthanide, "Solid", 164.93],
    [68, "Er", "Erbium", PeriodicTableLanthanide, "Solid", 167.26],
    [69, "Tm", "Thulium", PeriodicTableLanthanide, "Solid", 168.93],
    [70, "Yb", "Ytterbium", PeriodicTableLanthanide, "Solid", 173.05],
    [71, "Lu", "Lutetium", PeriodicTableLanthanide, "Solid", 174.97],
    [72, "Hf", "Hafnium", PeriodicTableTransitionMetal, "Solid", 178.49],
    [73, "Ta", "Tantalum", PeriodicTableTransitionMetal, "Solid", 180.95],
    [74, "W", "Tungsten", PeriodicTableTransitionMetal, "Solid", 183.84],
    [75, "Re", "Rhenium", PeriodicTableTransitionMetal, "Solid", 186.21],
    [76, "Os", "Osmium", PeriodicTableTransitionMetal, "Solid", 190.23],
    [77, "Ir", "Iridium", PeriodicTableTransitionMetal, "Solid", 192.22],
    [78, "Pt", "Platinum", PeriodicTableTransitionMetal, "Solid", 195.08],
    [79, "Au", "Gold", PeriodicTableTransitionMetal, "Solid", 196.97],
    [80, "Hg", "Mercury", PeriodicTableTransitionMetal, "Liquid", 200.59],
    [81, "Tl", "Thallium", PeriodicTablePostTransitionMetal, "Solid", 204.38],
    [82, "Pb", "Lead", PeriodicTablePostTransitionMetal, "Solid", 207.2],
    [83, "Bi", "Bismuth", PeriodicTablePostTransitionMetal, "Solid", 208.98],
    [84, "Po", "Polonium", PeriodicTablePostTransitionMetal, "Solid", 209],
    [85, "At", "Astatine", PeriodicTableHalogen, "Solid", 210],
    [86, "Rn", "Radon", PeriodicTableNobleGas, "Gas", 222],
    [87, "Fr", "Francium", PeriodicTableAlkaliMetal, "Solid", 223],
    [88, "Ra", "Radium", PeriodicTableAlkalineEarthMetal, "Solid", 226],
    [89, "Ac", "Actinium", PeriodicTableActinide, "Solid", 227],
    [90, "Th", "Thorium", PeriodicTableActinide, "Solid", 232.04],
    [91, "Pa", "Protactinium", PeriodicTableActinide, "Solid", 231.04],
    [92, "U", "Uranium", PeriodicTableActinide, "Solid", 238.03],
    [93, "Np", "Neptunium", PeriodicTableActinide, "Solid", 237],
    [94, "Pu", "Plutonium", PeriodicTableActinide, "Solid", 244],
    [95, "Am", "Americium", PeriodicTableActinide, "Solid", 243],
    [96, "Cm", "Curium", PeriodicTableActinide, "Solid", 247],
    [97, "Bk", "Berkelium", PeriodicTableActinide, "Solid", 247],
    [98, "Cf", "Californium", PeriodicTableActinide, "Solid", 251],
    [99, "Es", "Einsteinium", PeriodicTableActinide, "Solid", 252],
    [100, "Fm", "Fermium", PeriodicTableActinide, "Unknown", 257],
    [101, "Md", "Mendelevium", PeriodicTableActinide, "Unknown", 258],
    [102, "No", "Nobelium", PeriodicTableActinide, "Unknown", 259],
    [103, "Lr", "Lawrencium", PeriodicTableActinide, "Unknown", 266],
    [104, "Rf", "Rutherfordium", PeriodicTableTransitionMetal, "Unknown", 267],
    [105, "Db", "Dubnium", PeriodicTableTransitionMetal, "Unknown", 268],
    [106, "Sg", "Seaborgium", PeriodicTableTransitionMetal, "Unknown", 269],
    [107, "Bh", "Bohrium", PeriodicTableTransitionMetal, "Unknown", 270],
    [108, "Hs", "Hassium", PeriodicTableTransitionMetal, "Unknown", 269],
    [109, "Mt", "Meitnerium", PeriodicTableTransitionMetal, "Unknown", 278],
    [110, "Ds", "Darmstadtium", PeriodicTableTransitionMetal, "Unknown", 281],
    [111, "Rg", "Roentgenium", PeriodicTableTransitionMetal, "Unknown", 282],
    [112, "Cn", "Copernicium", PeriodicTableTransitionMetal, "Unknown", 285],
    [113, "Nh", "Nihonium", PeriodicTablePostTransitionMetal, "Unknown", 286],
    [114, "Fl", "Flerovium", PeriodicTablePostTransitionMetal, "Unknown", 289],
    [115, "Mc", "Moscovium", PeriodicTablePostTransitionMetal, "Unknown", 290],
    [116, "Lv", "Livermorium", PeriodicTablePostTransitionMetal, "Unknown", 293],
    [117, "Ts", "Tennessine", PeriodicTableHalogen, "Unknown", 294],
    [118, "Og", "Oganesson", PeriodicTableNobleGas, "Unknown", 294]
];

@implementation PeriodicTable : CPObject

/*
    Returns the categories, in the order of the table.
*/
+ (CPArray)categories
{
    return [PeriodicTableAlkaliMetal, PeriodicTableAlkalineEarthMetal, PeriodicTableTransitionMetal,
            PeriodicTablePostTransitionMetal, PeriodicTableMetalloid, PeriodicTableNonmetal,
            PeriodicTableHalogen, PeriodicTableNobleGas, PeriodicTableLanthanide, PeriodicTableActinide];
}

+ (CPArray)states
{
    return [@"Solid", @"Liquid", @"Gas", @"Unknown"];
}

/*
    Returns a new array of mutable dictionaries, one for each element, with the keys number,
    symbol, name, category, state, mass and radioactive.

    An element is radioactive when it has no stable isotope: technetium (43), promethium (61)
    and every element from bismuth (83) onward.
*/
+ (CPArray)elements
{
    var elements = [];

    for (var i = 0; i < PeriodicTableRows.length; i++)
    {
        var row = PeriodicTableRows[i],
            number = row[0];

        elements.push([CPMutableDictionary dictionaryWithObjectsAndKeys:
            number, @"number",
            row[1], @"symbol",
            row[2], @"name",
            row[3], @"category",
            row[4], @"state",
            row[5], @"mass",
            (number === 43 || number === 61 || number >= 83), @"radioactive"]);
    }

    return elements;
}

@end
