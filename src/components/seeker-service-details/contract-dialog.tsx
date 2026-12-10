import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { getApiErrorMessage } from "@/lib/api-error";
import { useLazyGetContractPdfQuery } from "@/redux/apis/seeker.api";
import { cn } from "cn";
import { CircleCheck, FileText, LoaderCircle } from "lucide-react";
import { downloadBase64Pdf } from "./service-details-utils";

type ContractDialogProps = {
  jobId: string;
  className?: string;
};

/** "Download Contract": the signed contract as a PDF (GET /jobs/{id}/contract/pdf). */
export function ContractDialog({ jobId, className }: ContractDialogProps) {
  const [getContract, { isFetching, error }] = useLazyGetContractPdfQuery();

  const download = async () => {
    const result = await getContract(jobId);
    const pdf = result.data?.data;
    if (!pdf?.pdfBase64) return;
    downloadBase64Pdf(pdf.pdfBase64, pdf.filename || `contract-${jobId}.pdf`);
  };

  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button type="button" className={cn("h-11", className)}>
          Download Contract
        </Button>
      </DialogTrigger>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Contract Paper</DialogTitle>
          <DialogDescription className="sr-only">
            Download the contract for this service as a PDF.
          </DialogDescription>
        </DialogHeader>
        <div className="flex flex-col items-center gap-4 text-center">
          <CircleCheck className="size-20 text-primary" aria-hidden />
          <p className="text-lg font-medium text-foreground">
            Contract Paper Generated
          </p>
          <div className="flex w-full justify-center rounded-lg bg-muted p-4">
            <div className="flex items-center gap-3 rounded-lg bg-card px-5 py-3 text-left">
              <FileText className="size-8 text-destructive" aria-hidden />
              <div className="flex flex-col text-sm">
                <span className="font-medium text-foreground">
                  Contract Paper
                </span>
                <span className="text-muted-foreground">PDF document</span>
              </div>
            </div>
          </div>
        </div>
        {error && (
          <p role="alert" className="text-sm text-destructive">
            {getApiErrorMessage(error, "Failed to download contract.")}
          </p>
        )}
        <DialogFooter className="gap-3 sm:gap-3">
          <DialogClose asChild>
            <Button type="button" variant="outline" className="h-11 sm:flex-1">
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="button"
            disabled={isFetching}
            onClick={() => void download()}
            className="h-11 sm:flex-1"
          >
            {isFetching && (
              <LoaderCircle className="animate-spin" aria-hidden />
            )}
            Download PDF
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
