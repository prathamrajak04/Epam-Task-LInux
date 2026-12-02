# Typed dictionary: We explicitely define the type of value each key should have to reduce run time errors

from typing import TypedDict
class Fruits(TypedDict):
    name:str
    quant:int
    amount:float
fruit=Fruits(name="Apple",quant=10,amount=150.5)
print(fruit)

#Union: Allows a variable to have more than one type.

from typing import Union
def cube(x: Union[int,float])->float:
    return x**3
x=25
x=1.25
print(cube(x))

#Optional: Allows a variable to be of a certain type or None.

from typing import Optional
def nice_message(name:Optional[str])->None:
    if name is None:
        print("Hello, unknown person!")
    else:
        print(f"Hello, {name}!")
nice_message(None)
nice_message("John")

#Any: Allows a variable to be of any type

from typing import Any
def print_val(x:Any):
    print(x)
print_val(2006)
print_val("Hi my name is shubhi")
print_val([6,10,2006,21,5,2005])

#Lambda: it can take any number of arguments but can have only one expression

square=lambda x: x*x
print(square(5))
