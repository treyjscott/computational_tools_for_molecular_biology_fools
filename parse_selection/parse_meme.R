require(jsonlite)
require(seqinr)
require(ape)


'
This program parses MEME .json files

Use: 
meme_results <- parse_MEME(MEME.json, gene1)

required parameters:
  infile - .json output from MEME
  alnfile - codon alignment used in analysis
  refgene - gene name in alignment to use as a reference for sites
  
output (saved to current directory):
dataframe with meme data and a column with focal amino acids and site positions

'
parse_MEME <- function(infile, alnfile, refgene) {
  # read in json file
  meme_res <- read_json(path = infile)
  # get meme results
  meme_list <- lapply(meme_res$MLE$content$`0`, FUN = function(x){
    df <- t(as.data.frame(unlist(x)))
    #names(df) <- unlist(meme_res$MLE$headers)
    return(df)
  })
  meme_df <- as.data.frame(do.call(rbind, meme_list))
  names(meme_df) <- unlist(lapply(meme_res$MLE$headers, FUN = function(x){x[[1]]}))
  meme_df$Site <- 1:nrow(meme_df)
  # read in alignment and turn into protein
  aln <- read.fasta(alnfile)
  prot <- lapply(aln, FUN = function(x){translate(x)})
  # find and extract aligning sites
  sites <- which(prot[[refgene]] != 'X')
  meme_df$Reference_AA <- unlist(prot[[refgene]])
  meme_df <- meme_df[which(meme_df$Site %in% sites),]
  meme_df$Site <- 1:nrow(meme_df)
  # return output
  return(meme_df)
}
