---
issue_id: "SF-P1-CORE-158"
name: "Class::method cites are accurate"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Class::method cites are accurate.

**Test case:** Read 38 distinct `::name` targets from docs/architecture/README.md (and 06 rows) in the code and checked each is the cited behaviour.

**Result:** OrderController::store/create/capture/cancel (create holds the minimum-amount and slot checks, :53-86; cancel :137); Order::advanceTo (:85, stamps skipped steps), ::expireIfDue (:104), ::advanceByCode, ::advanceLocked, ::newPickupToken; OrderCapture::capture, ::refundIfPaid; Refunds::refund (:33), ::__construct (:20, takes PaymentGateway); PartnerOrderController::advance (:40), ::handover (:58); StripeWebhookController::__invoke; StripeGateway::capture (:55), ::refund (:88); CheckoutQuoter::quote; PickupSlots::STEP = 15; AdminPolicy::superAdmin; User::canAccessPanel, ::sendEmailVerificationNotification; EmailCodes::send, ::consume; RegisterRequest::universityEmail; AuthController::register, ::login, ::session; ApiError::PaymentRefunded, ::status; AppServiceProvider::boot and devCommandsEnabled (:102); PaymentServiceProvider::register; RatingController::update; AdminPanelProvider::panel; FaqPolicy::delete; FaqActions::row (has DeleteAction); TagResource::table (delete action). All exist and do what the diagram says. routes/web.php:32 is the devCommandsEnabled block.

**Conclusion:** Pass. No wrong citation found.
