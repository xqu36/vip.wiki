## Synthesize a .cpp File

1.    Select “Create New Project” and enter a name.
<img src="images/newproj.png" width=80>

2.    Select the proper board for your project.

3.    Move your synthesizable code into the src folder for your project. You must
 ensure that it will compile and does not use dynamically allocated memory.

4.    Click the green arrow button to run C Synthesis.
<img src="images/synthbutton.png" width=40>

5.    If your program synthesizes successfully, you will not encounter any errors,
 and a new tab will appear. This tab displays some statistics about your file such 
as BRAM utilization.
<img src="images/report.png" width=400>

6.    Once you have a synthesized file, you need to create a testbench to ensure 
that the synthesizable version still behaves appropriately. To do this, either add 
new files or import a test suite under “Test Bench.”
<img src="images/sidebar.png" width=200>

7.    Run a software simulation.
 <img src="images/simbutton.png" width=40>

8.    Once all of your tests have been completed and you have verified that your 
code works, you must ensure that it will be compatible with the limitations of your
 hardware by checking its statistics.
<img src="images/util1.png" width=400>


## Export an IP Block

9.    To export an IP block that can be imported into plain Vivado, click “Export RTL,”
 or the small square icon on the toolbar.
<img src="images/ipbutton.png" width=40>

10.    Select “Okay.”
<img src="images/exportedblock.png" width=400>
 