   // Attach a click event listener to the delete button
   document.getElementById('deleteButton').addEventListener('click', function() {
    // Use SweetAlert2 to show a confirmation dialog
    Swal.fire({
        title: 'Are you sure?',
        text: 'You won\'t be able to revert this!',
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#3085d6',
        cancelButtonColor: '#d33',
        confirmButtonText: 'Yes, delete it!'
    }).then((result) => {
        // If the user clicks 'Yes', perform the delete action
        if (result.isConfirmed) {
            // Call your delete function or perform delete action here
            Swal.fire(
                'Deleted!',
                'Your data has been deleted.',
                'success'
            );
        }
    });
});
