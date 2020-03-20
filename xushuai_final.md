# Power Circuit and Monitor Power Consumption
## Introduction
As a fundamental component of the project of Smart Cities, the power supply system is required to provide the power to the whole system, including camera, Arduino, FPGA and its peripheral. This wiki report will delineate the circuit design of the power supply system and how to connect each element in the circuit. In the aspect of the internal characteristics, the wiki also contains the implementation on how to monitor the power consumption of the load. In addition, things that can be improved in future are listed in this report as well.
## Circuit Design and Hardware Connection
The circuit system is made up of an [AC-DC converter](https://www.cui.com/product/resource/vms-60.pdf), a [5V buck voltage regulator](https://www.pololu.com/product/2851), and two power replay.    
<img src="images/powerSystemPic/PSschematicsRevise.PNG" width=700>    
The choice of each component is based on the two aspects of specification of each load-voltage and current required. For example, the AC-DC converter should have output voltage and current: V_converter=max(V_Arduino,V_Camera,V_FPGA), I_Converter=I_BuckRegulator+I_Camera+I_FPGA; And the usage of voltage regulator is decided based on if there is load that has different voltage required from the converter, and in this case, 5V buck voltage regulator is applied to step down the converter output to power Arduino.    
<img src="images/powerSystemPic/table.PNG" width=700>   
In addition, the power relay is controlled by Arduino which contains the feature of DeadmanSwitch.
## Monitoring Power Consumption of the load
The method to monitor the power consumption is to connect 1 ohm resistor to the monitored load in series with one terminal connected to ground. And use FPGA's(PYNQ) Arduino Interface to measure the voltage at the positive terminal of the resistor. The reason why to use 1 ohm resistor is that this method yields to V_r=I_r, so that P_load=V_ps*I_ps-(V_r)^2.    <img src="images/powerSystemPic/powerConsumption.PNG" width=700>   
The code from voltageRead.py shows how to read the voltage of the resistor from PYNQ Z1 Arduino IO pin:
```c
from pynq import Overlay
Overlay("base.bit").download
from pynq.iop import ARDUINO
from pynq.iop import Arduino_Analog
#from pynq.iop import ARDUINO_GROVE_A1
#grove peripheral: groveA1 contains pinA0&pinA1 of pynq
analog1=Arduino_Analog(ARDUINO,[0]) #analog pin 0
value=analog1.read() 
print(value)
```
However, there is an issue on outputting the correct voltage value for the circuit designed for testing.     
<img src="images/powerSystemPic/test.PNG" width=700>   
<img src="images/powerSystemPic/IMG_0035.JPG" width=700>   
<img src="images/powerSystemPic/readAnalogPYNQ.PNG" width=700>  
<img src="images/powerSystemPic/readAnalogPYNQ2.PNG" width=700>  
Meanwhile, the Arduino Uno can read the voltage value correctly:   
<img src="images/powerSystemPic/readAnalogUNO.PNG" width=700> 
```c
/*

*/
int analog0=0; //analog 0
void setup() {
    analogReference(DEFAULT);
    Serial.begin(9600);
}

void loop() {
    double data=analogRead(analog0); //convert the integer type of input data to double in order for the conversion for voltage
    Serial.println(data*5/1023); //conversion from data in sample units to data in voltage
    delay(500);
}
```  
Therefore, the Arduino Interface on PYNQ might have power losses that causes the incorrect read.    
## Next Steps  
+ Since the Arduino Interface on PYNQ malfunctions, it can also be tried to use PMOD interface which has ADC implementation-reading the analog voltage. 
