require(jsonlite)
require(seqinr)
require(ape)


'
This program parses SLAC .json files

Use: 
SLAC_reconstructions(SLAC.json)

required parameters:
  infile - .json output from slac
optional parameters:
  outfile - name of output file
  
output (saved to current directory):
.tree - tree with node labels corresponding to reconstructed sequences
.fa - reconstructed amino acid sequences (aligned)
.raw.fa - reconstructed amino acid sequences (unaligned)

'
SLAC_reconstructions <- function(infile, outfile = paste0(infile,'.recon.fa')) {
  # remove outfiles if they already exist
  if (file.exists(outfile)) {
    system(paste0('rm ', outfile))
  }
  if (file.exists(paste0(outfile,'.raw'))) {
    system(paste0('rm ', outfile, '.raw'))
  }
  # read in json file
  slac_res <- read_json(path = infile)
  # output reference tree
  write(slac_res$input$trees$`0`, file = paste0(outfile,'.tree'))
  # loop through branch reconstructions and output data
  for (b in 1:length(slac_res$`branch attributes`$`0`)) {
    id <- names(slac_res$`branch attributes`$`0`)[b]
    info <- slac_res$`branch attributes`$`0`[[id]]
    recon <- paste(unlist(info$`amino-acid`), collapse = '')
    write.fasta(as.list(recon), id, file.out = outfile, open = 'a')
    recon_unaligned <- lapply(recon, FUN = function(x){gsub('-','',x)})
    write.fasta(as.list(recon_unaligned), id, file.out = paste0(outfile,'.raw.fa'), open = 'a')
  }
}