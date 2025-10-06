({
    downloadFile: function (base64Content, filename) {
        // Crear un enlace de descarga dinámico
        let link = document.createElement("a");
        link.href = "data:application/octet-stream;base64," + base64Content;
        link.download = filename;
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }
});