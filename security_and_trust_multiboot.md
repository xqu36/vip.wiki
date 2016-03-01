### Multiboot Outline
The purpose of this document is to fully flesh out all the subtle technical details and requirements of the Multiboot process. For clarification, this document defines Multiboot as the process of establishing a secure boot mechanism (Git Issue #XX), the capabilities of falling back to a functional "Golden" image in the case of an error (Git Issue #XX), and the ability of the initial First Stage Boot Loader (iFSBL) to load newer versions of firmware from the SD card to the board's QSPI flash memory (Git Issue #XX). Additionally, this document contains an outline of S&T's current list of questions, misunderstandings, and problems regarding the Multiboot process. 

It is imperative that the Multiboot process be completed before the first release of the functional product. Without this process in place, field units are susceptible to malicious attackers installing unauthenticated custom builds as well as creating a foothold for potential DOS scenarios--all of which subverts the integrity and accessibility of the field units.  

Secure Boot Process

FallBack vs. Multiboot

To avoid confusion, 

Loading New Version of Firmware
