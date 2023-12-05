<!-- Edit modal content for Payment_types -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- Payment Type ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_payment_type_id" class="form-label">Payment Type ID:</label>
                        <input type="text" id="edit_payment_type_id" name="edit_payment_type_id" class="form-control" disabled>
                    </div>

                    <!-- Payment Type Name -->
                    <div class="mb-3">
                        <label for="edit_payment_type_name" class="form-label">Payment Type Name:</label>
                        <input class="form-control" type="text" id="edit_payment_type_name" name="edit_payment_type_name" required
                            placeholder="Payment Type Name">
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_created" class="form-label">Created Date:</label>
                        <input type="text" id="edit_created" name="edit_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label">Last Modified:</label>
                        <input type="text" id="edit_modified" name="edit_modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
