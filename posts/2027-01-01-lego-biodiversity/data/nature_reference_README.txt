# nature_reference.csv

Real-world numbers that the post compares the LEGO tags against.

- `described_species`: named species per group from the Catalogue of Life (https://www.catalogueoflife.org/). Mammals exclude humans.
- `biomass_gtc`: global biomass in gigatons of carbon from Bar-On, Phillips, and Milo (2018), "The biomass distribution on Earth", PNAS 115(25): 6506-6511, https://doi.org/10.1073/pnas.1711842115, Table 1. `biomass_rows` names the rows of that table that were summed.
- Mammal biomass is wild mammals (0.00734) plus livestock (0.10715). Humans (0.05537) are left out because the LEGO tags do not cover people.
- Reptiles are not in Table 1. The value here, 0.003 Gt C, is the best estimate given in the paper's supplementary text (section "Reptiles"), where the authors put its uncertainty at two orders of magnitude and for that reason left it out of the main text.
- Amphibians are absent. The supplement says a robust estimate was not possible and offers only a deliberately crude upper bound of 0.1 Gt C, which the authors say cannot be compared with the other vertebrate groups.

The numbers were copied from the table compiled for a separate manuscript on open species range maps.
